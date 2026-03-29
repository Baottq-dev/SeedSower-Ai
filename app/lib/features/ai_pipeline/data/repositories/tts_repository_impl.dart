import 'dart:async';
import 'dart:developer' as dev;
import 'dart:isolate';
import 'dart:typed_data';

import 'package:seedsower_ai/core/constants/model_manifest.dart';
import 'package:seedsower_ai/core/utils/device_info.dart';
import 'package:seedsower_ai/core/utils/text_segmenter.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/kokoro_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/piper_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/tts_state.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/tts_repository.dart';
import 'package:seedsower_ai/features/onboarding/data/services/storage_service.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

// ---------------------------------------------------------------------------
// Worker isolate protocol
// ---------------------------------------------------------------------------

/// Message sent from main isolate → worker to synthesize text.
class _SynthesizeRequest {
  const _SynthesizeRequest({
    required this.text,
    required this.speakerId,
    required this.speed,
    required this.outputPath,
    required this.needsKokoro,
    required this.needsPiper,
  });

  final String text;
  final int speakerId;
  final double speed;
  final String outputPath;
  final bool needsKokoro;
  final bool needsPiper;
}

/// Message sent from main isolate → worker on startup with model paths.
class _InitRequest {
  const _InitRequest({
    required this.kokoroModelPath,
    required this.kokoroVoicesPath,
    required this.kokoroTokensPath,
    required this.kokoroDirPath,
    required this.kokoroThreads,
    required this.piperModelPath,
    required this.piperTokensPath,
    required this.piperDirPath,
    required this.piperThreads,
  });

  final String kokoroModelPath;
  final String kokoroVoicesPath;
  final String kokoroTokensPath;
  final String kokoroDirPath;
  final int kokoroThreads;
  final String piperModelPath;
  final String piperTokensPath;
  final String piperDirPath;
  final int piperThreads;
}

/// Sentinel: shut down the worker isolate.
class _ShutdownRequest {
  const _ShutdownRequest();
}

/// Response from worker → main for a synthesis request.
class _SynthesizeResponse {
  const _SynthesizeResponse({required this.outputPath, this.error});
  final String outputPath;
  final String? error;
}

/// Long-lived worker isolate entry point.
///
/// Receives an [_InitRequest] first (model paths), then processes
/// [_SynthesizeRequest]s using persistent TTS engines. Responds with
/// [_SynthesizeResponse] for each request. Shuts down on [_ShutdownRequest].
///
/// Uses a **two-pass** approach for bilingual text: synthesises all English
/// segments with Kokoro, then all Vietnamese segments with Piper, then
/// interleaves audio chunks in the original segment order. Both engines stay
/// loaded for the lifetime of the worker — no repeated loading.
void _ttsWorkerEntryPoint(SendPort mainSendPort) {
  final workerReceivePort = ReceivePort();
  mainSendPort.send(workerReceivePort.sendPort);

  sherpa.OfflineTts? kokoro;
  sherpa.OfflineTts? piper;

  workerReceivePort.listen((message) {
    if (message is _InitRequest) {
      // Initialize FFI bindings and load models once.
      sherpa.initBindings();

      if (message.kokoroModelPath.isNotEmpty) {
        final cfg = sherpa.OfflineTtsConfig(
          model: sherpa.OfflineTtsModelConfig(
            kokoro: sherpa.OfflineTtsKokoroModelConfig(
              model: message.kokoroModelPath,
              voices: message.kokoroVoicesPath,
              tokens: message.kokoroTokensPath,
              dataDir: message.kokoroDirPath,
            ),
            numThreads: message.kokoroThreads,
          ),
        );
        kokoro = sherpa.OfflineTts(cfg);
      }

      if (message.piperModelPath.isNotEmpty) {
        final cfg = sherpa.OfflineTtsConfig(
          model: sherpa.OfflineTtsModelConfig(
            vits: sherpa.OfflineTtsVitsModelConfig(
              model: message.piperModelPath,
              tokens: message.piperTokensPath,
              dataDir: message.piperDirPath,
            ),
            numThreads: message.piperThreads,
          ),
        );
        piper = sherpa.OfflineTts(cfg);
      }

      // Acknowledge init complete.
      mainSendPort.send(const _SynthesizeResponse(outputPath: ''));
    } else if (message is _SynthesizeRequest) {
      try {
        final result = _processRequest(message, kokoro, piper);
        mainSendPort.send(_SynthesizeResponse(outputPath: result));
      } catch (e) {
        mainSendPort
            .send(_SynthesizeResponse(outputPath: message.outputPath, error: '$e'));
      }
    } else if (message is _ShutdownRequest) {
      kokoro?.free();
      piper?.free();
      workerReceivePort.close();
      Isolate.exit();
    }
  });
}

/// Process a single synthesis request within the worker isolate.
String _processRequest(
  _SynthesizeRequest req,
  sherpa.OfflineTts? kokoro,
  sherpa.OfflineTts? piper,
) {
  final segments = TextSegmenter.segment(req.text);

  // Guard: nothing to synthesize.
  if (segments.isEmpty) return req.outputPath;

  // Fast path: single segment, single engine.
  if (segments.length == 1) {
    return _synthesizeSingleSegment(req, segments[0], kokoro, piper);
  }

  // Two-pass bilingual synthesis.
  const targetRate = 24000;
  final audioChunks = List<Float32List?>.filled(segments.length, null);

  // Pass 1: English segments → Kokoro
  if (req.needsKokoro && kokoro != null) {
    for (var i = 0; i < segments.length; i++) {
      if (!segments[i].isEnglish) continue;
      final audio = kokoro.generate(
        text: segments[i].text,
        sid: req.speakerId,
        speed: req.speed,
      );
      audioChunks[i] = audio.sampleRate == targetRate
          ? audio.samples
          : _resample(audio.samples, audio.sampleRate, targetRate);
    }
  }

  // Pass 2: Vietnamese segments → Piper
  if (req.needsPiper && piper != null) {
    for (var i = 0; i < segments.length; i++) {
      if (segments[i].isEnglish) continue;
      final audio = piper.generate(
        text: segments[i].text,
        sid: req.speakerId,
        speed: req.speed,
      );
      audioChunks[i] = audio.sampleRate == targetRate
          ? audio.samples
          : _resample(audio.samples, audio.sampleRate, targetRate);
    }
  }

  // Merge: concatenate in original segment order with silence gaps at
  // language switches.
  final filled = audioChunks.whereType<Float32List>().toList();
  if (filled.isEmpty) return req.outputPath;

  // 150ms silence at 24kHz = 3600 samples.
  const silenceSamples = 3600;
  final silence = Float32List(silenceSamples);

  final gapCount = _countLanguageSwitches(segments, audioChunks);
  final totalLen =
      filled.fold(0, (s, c) => s + c.length) + gapCount * silenceSamples;
  final combined = Float32List(totalLen);
  var offset = 0;

  bool? prevIsEnglish;
  for (var i = 0; i < segments.length; i++) {
    final chunk = audioChunks[i];
    if (chunk == null) continue;
    if (prevIsEnglish != null && prevIsEnglish != segments[i].isEnglish) {
      combined.setAll(offset, silence);
      offset += silenceSamples;
    }
    combined.setAll(offset, chunk);
    offset += chunk.length;
    prevIsEnglish = segments[i].isEnglish;
  }

  sherpa.writeWave(
    filename: req.outputPath,
    samples: combined,
    sampleRate: targetRate,
  );
  return req.outputPath;
}

/// Fast path for a single-segment response (pure English or pure Vietnamese).
String _synthesizeSingleSegment(
  _SynthesizeRequest req,
  TextSegment segment,
  sherpa.OfflineTts? kokoro,
  sherpa.OfflineTts? piper,
) {
  final tts = segment.isEnglish ? kokoro : piper;
  if (tts == null) return req.outputPath;

  final audio = tts.generate(
    text: segment.text,
    sid: req.speakerId,
    speed: req.speed,
  );
  sherpa.writeWave(
    filename: req.outputPath,
    samples: audio.samples,
    sampleRate: audio.sampleRate,
  );
  return req.outputPath;
}

Float32List _resample(Float32List input, int fromRate, int toRate) {
  if (fromRate == toRate) return input;
  final ratio = fromRate / toRate;
  final outLen = (input.length / ratio).ceil();
  final out = Float32List(outLen);
  for (var i = 0; i < outLen; i++) {
    final srcPos = i * ratio;
    final lo = srcPos.floor().clamp(0, input.length - 1);
    final hi = (lo + 1).clamp(0, input.length - 1);
    final frac = srcPos - lo;
    out[i] = input[lo] * (1.0 - frac) + input[hi] * frac;
  }
  return out;
}

/// Counts how many adjacent segment pairs have different languages.
int _countLanguageSwitches(
  List<TextSegment> segments,
  List<Float32List?> audioChunks,
) {
  int count = 0;
  bool? prevIsEnglish;
  for (var i = 0; i < segments.length; i++) {
    if (audioChunks[i] == null) continue;
    if (prevIsEnglish != null && prevIsEnglish != segments[i].isEnglish) {
      count++;
    }
    prevIsEnglish = segments[i].isEnglish;
  }
  return count;
}

// ---------------------------------------------------------------------------
// TtsRepositoryImpl
// ---------------------------------------------------------------------------

/// Which TTS engines are currently configured.
enum _LoadedTts { none, kokoro, piper, both }

/// Concrete [TtsRepository] with bilingual per-segment routing.
///
/// Synthesis runs in a **long-lived worker isolate** that loads Kokoro and
/// Piper engines once and reuses them across all turns. This eliminates the
/// ~1-2s overhead of loading ONNX models from disk on every call.
///
/// Communication uses [SendPort]/[ReceivePort]: main sends
/// [_SynthesizeRequest], worker replies with [_SynthesizeResponse].
class TtsRepositoryImpl implements TtsRepository {
  TtsRepositoryImpl({
    required KokoroService kokoroService,
    required PiperService piperService,
    required StorageService storageService,
    required DeviceTier deviceTier,
  })  : _kokoro = kokoroService,
        _piper = piperService,
        _storage = storageService,
        _deviceTier = deviceTier;

  final KokoroService _kokoro;
  final PiperService _piper;
  final StorageService _storage;
  final DeviceTier _deviceTier;

  _LoadedTts _loaded = _LoadedTts.none;

  /// Worker isolate handle — null until [loadModel] is called.
  Isolate? _workerIsolate;
  SendPort? _workerSendPort;

  /// Pending synthesis responses from the worker.
  final _pendingResponses = <Completer<_SynthesizeResponse>>[];

  /// Subscription to the worker's ReceivePort.
  StreamSubscription<dynamic>? _workerSubscription;

  @override
  TtsState get state =>
      _loaded == _LoadedTts.piper ? _piper.state : _kokoro.state;

  @override
  Stream<TtsState> get stateStream =>
      _loaded == _LoadedTts.piper ? _piper.stateStream : _kokoro.stateStream;

  /// Pre-loads both TTS engines (resolves paths) and spawns the worker.
  @override
  Future<void> loadModel() async {
    await _ensureKokoroLoaded();
    await _ensurePiperLoaded();
    await _ensureWorkerSpawned();
  }

  @override
  Future<void> unloadModel() async {
    await _shutdownWorker();
    await _kokoro.unloadModel();
    await _piper.unloadModel();
    _loaded = _LoadedTts.none;
  }

  /// Synthesize [text] to a WAV file via the persistent worker isolate.
  @override
  Future<String> synthesizeToFile(
    String text, {
    int speakerId = 0,
    double speed = 1.0,
    required String outputPath,
  }) async {
    // Determine which engines the text actually needs.
    final segments = TextSegmenter.segment(text);
    final needsKokoro = segments.any((s) => s.isEnglish);
    final needsPiper = segments.any((s) => !s.isEnglish);

    if (needsKokoro) await _ensureKokoroLoaded();
    if (needsPiper) await _ensurePiperLoaded();

    // If injected test doubles are present, use synchronous fallback
    // because test doubles only exist in the main isolate.
    if (_kokoro.modelPath == null && _piper.modelPath == null) {
      return _synthesizeSynchronously(
        text: text,
        speakerId: speakerId,
        speed: speed,
        outputPath: outputPath,
      );
    }

    // Ensure the worker is running (spawned lazily on first use if loadModel
    // wasn't called explicitly).
    await _ensureWorkerSpawned();

    // Send request to worker and wait for response.
    final completer = Completer<_SynthesizeResponse>();
    _pendingResponses.add(completer);

    _workerSendPort!.send(_SynthesizeRequest(
      text: text,
      speakerId: speakerId,
      speed: speed,
      outputPath: outputPath,
      needsKokoro: needsKokoro,
      needsPiper: needsPiper,
    ));

    final response = await completer.future;
    if (response.error != null) {
      throw Exception('TTS worker error: ${response.error}');
    }
    return response.outputPath;
  }

  /// Synchronous synthesis — only used in tests / by [synthesize].
  @override
  (Float32List samples, int sampleRate) synthesize(
    String text, {
    int speakerId = 0,
    double speed = 1.0,
  }) {
    if (_loaded == _LoadedTts.piper) {
      return _piper.synthesize(text, speakerId: speakerId, speed: speed);
    }
    return _kokoro.synthesize(text, speakerId: speakerId, speed: speed);
  }

  @override
  int get numSpeakers =>
      _loaded == _LoadedTts.piper ? _piper.numSpeakers : _kokoro.numSpeakers;

  @override
  int get sampleRate =>
      _loaded == _LoadedTts.piper ? _piper.sampleRate : _kokoro.sampleRate;

  @override
  Future<void> dispose() async {
    await _shutdownWorker();
    await _kokoro.dispose();
    await _piper.dispose();
    _loaded = _LoadedTts.none;
  }

  // ---------------------------------------------------------------------------
  // Worker lifecycle
  // ---------------------------------------------------------------------------

  Future<void> _ensureWorkerSpawned() async {
    if (_workerIsolate != null) return;

    // Both model paths must be resolved before we can initialize the worker.
    // Skip spawning if neither engine has a path (test doubles only).
    if (_kokoro.modelPath == null && _piper.modelPath == null) return;

    final receivePort = ReceivePort();
    _workerIsolate = await Isolate.spawn(
      _ttsWorkerEntryPoint,
      receivePort.sendPort,
    );

    // First message from worker is its SendPort.
    final completer = Completer<SendPort>();
    _workerSubscription = receivePort.listen((message) {
      if (message is SendPort) {
        completer.complete(message);
      } else if (message is _SynthesizeResponse) {
        if (_pendingResponses.isNotEmpty) {
          _pendingResponses.removeAt(0).complete(message);
        }
      }
    });

    _workerSendPort = await completer.future;

    // Send init request with model paths.
    final initCompleter = Completer<_SynthesizeResponse>();
    _pendingResponses.add(initCompleter);

    _workerSendPort!.send(_InitRequest(
      kokoroModelPath: _kokoro.modelPath ?? '',
      kokoroVoicesPath: _kokoro.voicesPath ?? '',
      kokoroTokensPath: _kokoro.tokensPath ?? '',
      kokoroDirPath: _kokoro.dataDirPath ?? '',
      kokoroThreads: _kokoro.numThreads,
      piperModelPath: _piper.modelPath ?? '',
      piperTokensPath: _piper.tokensPath ?? '',
      piperDirPath: _piper.dataDirPath ?? '',
      piperThreads: _piper.numThreads,
    ));

    await initCompleter.future;
    dev.log(
      '[TTS] Worker isolate ready (kokoro=${_kokoro.modelPath != null}, '
      'piper=${_piper.modelPath != null})',
      name: 'seedsower.tts',
    );
  }

  Future<void> _shutdownWorker() async {
    if (_workerIsolate == null) return;

    // Complete any pending requests with an error before shutdown.
    for (final c in _pendingResponses) {
      if (!c.isCompleted) {
        c.complete(const _SynthesizeResponse(
          outputPath: '',
          error: 'Worker shutting down',
        ));
      }
    }
    _pendingResponses.clear();

    _workerSendPort?.send(const _ShutdownRequest());
    await _workerSubscription?.cancel();
    _workerSubscription = null;
    _workerIsolate?.kill(priority: Isolate.beforeNextEvent);
    _workerIsolate = null;
    _workerSendPort = null;
  }

  // ---------------------------------------------------------------------------
  // Model loading helpers
  // ---------------------------------------------------------------------------

  Future<void> _ensureKokoroLoaded() async {
    if (_loaded == _LoadedTts.kokoro || _loaded == _LoadedTts.both) return;

    final manifest = getManifestForTier(_deviceTier);
    final tts = manifest.ttsModel;
    final archive = tts.archive!;
    final extractedDir = archive.extractedDirName;

    final modelPath = await _storage.getModelFilePath(
      AiModelType.tts,
      '$extractedDir/${tts.files[0].fileName}',
    );
    final voicesPath = await _storage.getModelFilePath(
      AiModelType.tts,
      '$extractedDir/${tts.files[1].fileName}',
    );
    final tokensPath = await _storage.getModelFilePath(
      AiModelType.tts,
      '$extractedDir/${tts.files[2].fileName}',
    );
    final ttsDir = await _storage.getModelDirectory(AiModelType.tts);
    final dataDirPath = '$ttsDir/$extractedDir/espeak-ng-data';

    await _kokoro.loadModel(
      modelPath: modelPath,
      voicesPath: voicesPath,
      tokensPath: tokensPath,
      dataDirPath: dataDirPath,
      numThreads: _deviceTier == DeviceTier.tier2Optimal ? 6 : 4,
    );
    _loaded = _loaded == _LoadedTts.piper ? _LoadedTts.both : _LoadedTts.kokoro;
  }

  Future<void> _ensurePiperLoaded() async {
    if (_loaded == _LoadedTts.piper || _loaded == _LoadedTts.both) return;

    final manifest = getManifestForTier(_deviceTier);
    final ttsVi = manifest.ttsViModel;
    final archive = ttsVi.archive!;
    final extractedDir = archive.extractedDirName;

    final modelPath = await _storage.getModelFilePath(
      AiModelType.ttsVi,
      '$extractedDir/${ttsVi.files[0].fileName}',
    );
    final tokensPath = await _storage.getModelFilePath(
      AiModelType.ttsVi,
      '$extractedDir/tokens.txt',
    );
    final ttsViDir = await _storage.getModelDirectory(AiModelType.ttsVi);
    final dataDirPath = '$ttsViDir/$extractedDir/espeak-ng-data';

    await _piper.loadModel(
      modelPath: modelPath,
      tokensPath: tokensPath,
      dataDirPath: dataDirPath,
      numThreads: _deviceTier == DeviceTier.tier2Optimal ? 6 : 4,
    );
    _loaded = _loaded == _LoadedTts.kokoro ? _LoadedTts.both : _LoadedTts.piper;
  }

  /// Fallback synchronous path used when test doubles are injected.
  /// In production [synthesizeToFile] always goes through the worker isolate.
  Future<String> _synthesizeSynchronously({
    required String text,
    required int speakerId,
    required double speed,
    required String outputPath,
  }) async {
    final segments = TextSegmenter.segment(text);

    // Guard: nothing to synthesize.
    if (segments.isEmpty) return outputPath;

    if (segments.length == 1) {
      if (segments[0].isEnglish) {
        final (samples, sampleRate) =
            _kokoro.synthesize(text, speakerId: speakerId, speed: speed);
        sherpa.writeWave(
          filename: outputPath,
          samples: samples,
          sampleRate: sampleRate,
        );
      } else {
        final (samples, sampleRate) =
            _piper.synthesize(text, speakerId: speakerId, speed: speed);
        sherpa.writeWave(
          filename: outputPath,
          samples: samples,
          sampleRate: sampleRate,
        );
      }
      return outputPath;
    }

    const targetRate = 24000;
    final chunks = <Float32List>[];
    for (final seg in segments) {
      final (samples, rate) = seg.isEnglish
          ? _kokoro.synthesize(seg.text, speakerId: speakerId, speed: speed)
          : _piper.synthesize(seg.text, speakerId: speakerId, speed: speed);
      chunks.add(
        rate == targetRate ? samples : _resample(samples, rate, targetRate),
      );
    }

    final totalLen = chunks.fold(0, (s, c) => s + c.length);
    final combined = Float32List(totalLen);
    var offset = 0;
    for (final c in chunks) {
      combined.setAll(offset, c);
      offset += c.length;
    }
    sherpa.writeWave(
      filename: outputPath,
      samples: combined,
      sampleRate: targetRate,
    );
    return outputPath;
  }
}
