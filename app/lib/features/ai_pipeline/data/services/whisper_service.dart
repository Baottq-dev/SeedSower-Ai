import 'dart:async';
import 'dart:developer' as dev;
import 'dart:typed_data';

import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;
import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/stt_result.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/stt_state.dart';

/// Wraps sherpa_onnx [OfflineRecognizer] + [VoiceActivityDetector]
/// for offline Whisper-based speech-to-text.
///
/// Usage:
/// 1. Call [loadModel] with paths to encoder, decoder, tokens, and VAD model.
/// 2. Call [transcribeSamples] with PCM Float32 audio at 16 kHz.
/// 3. Call [unloadModel] when done to free native memory.
class WhisperService {
  WhisperService();

  sherpa.OfflineRecognizer? _recognizer;
  sherpa.VoiceActivityDetector? _vad;

  final _stateController = StreamController<SttState>.broadcast();
  SttState _state = const SttNotLoaded();

  /// Current state.
  SttState get state => _state;

  /// Broadcast stream of state changes.
  Stream<SttState> get stateStream => _stateController.stream;

  // ------------------------------------------------------------------
  // Model lifecycle
  // ------------------------------------------------------------------

  /// Loads the Whisper model and Silero VAD.
  ///
  /// All paths must point to already-downloaded files on disk.
  Future<void> loadModel({
    required String encoderPath,
    required String decoderPath,
    required String tokensPath,
    required String vadModelPath,
    int numThreads = 4,
    String language = '',
  }) async {
    _setState(const SttLoading());
    final watch = Stopwatch()..start();
    dev.log(
      '[Benchmark] STT loadModel start: threads=$numThreads lang=$language',
      name: 'seedsower.benchmark',
    );
    try {
      final whisperConfig = sherpa.OfflineWhisperModelConfig(
        encoder: encoderPath,
        decoder: decoderPath,
        language: language,
        task: 'transcribe',
      );

      final modelConfig = sherpa.OfflineModelConfig(
        whisper: whisperConfig,
        tokens: tokensPath,
        modelType: 'whisper',
        numThreads: numThreads,
        debug: false,
      );

      _recognizer = sherpa.OfflineRecognizer(
        sherpa.OfflineRecognizerConfig(model: modelConfig),
      );

      final vadConfig = sherpa.VadModelConfig(
        sileroVad: sherpa.SileroVadModelConfig(
          model: vadModelPath,
          minSilenceDuration: 0.25,
          minSpeechDuration: 0.5,
          maxSpeechDuration: 30.0,
        ),
      );

      _vad = sherpa.VoiceActivityDetector(
        config: vadConfig,
        bufferSizeInSeconds: 30,
      );

      watch.stop();
      dev.log(
        '[Benchmark] STT loaded in ${watch.elapsedMilliseconds}ms',
        name: 'seedsower.benchmark',
      );
      _setState(const SttReady());
    } catch (e) {
      _setState(SttError(failure: SttFailed(error: e.toString())));
      rethrow;
    }
  }

  /// Frees native resources.
  Future<void> unloadModel() async {
    _recognizer?.free();
    _recognizer = null;
    _vad?.free();
    _vad = null;
    _setState(const SttNotLoaded());
  }

  // ------------------------------------------------------------------
  // Transcription
  // ------------------------------------------------------------------

  /// Transcribes PCM Float32 [samples] at [sampleRate] Hz.
  ///
  /// Returns an [SttResult] with the recognized text.
  /// Runs synchronously on the calling isolate — caller should wrap
  /// in `Isolate.run()` for large audio if needed.
  SttResult transcribeSamples(Float32List samples, {int sampleRate = 16000}) {
    _ensureReady();
    _setState(const SttProcessing());

    try {
      final stream = _recognizer!.createStream();
      stream.acceptWaveform(samples: samples, sampleRate: sampleRate);
      _recognizer!.decode(stream);
      final result = _recognizer!.getResult(stream);
      stream.free();

      final durationMs = (samples.length / sampleRate * 1000).round();
      _setState(const SttReady());
      return SttResult(text: result.text.trim(), durationMs: durationMs);
    } catch (e) {
      _setState(SttError(failure: SttFailed(error: e.toString())));
      rethrow;
    }
  }

  /// Transcribes audio using VAD to extract speech segments first.
  ///
  /// Better for recordings with leading/trailing silence.
  SttResult transcribeWithVad(Float32List samples, {int sampleRate = 16000}) {
    _ensureReady();
    if (_vad == null) {
      return transcribeSamples(samples, sampleRate: sampleRate);
    }

    _setState(const SttProcessing());

    try {
      _vad!.acceptWaveform(samples);
      _vad!.flush();

      final speechSegments = <Float32List>[];
      while (!_vad!.isEmpty()) {
        final segment = _vad!.front();
        speechSegments.add(segment.samples);
        _vad!.pop();
      }
      _vad!.reset();

      if (speechSegments.isEmpty) {
        _setState(const SttReady());
        return const SttResult(text: '', durationMs: 0);
      }

      // Concatenate all speech segments
      final totalLength =
          speechSegments.fold<int>(0, (sum, s) => sum + s.length);
      final allSpeech = Float32List(totalLength);
      var offset = 0;
      for (final segment in speechSegments) {
        allSpeech.setRange(offset, offset + segment.length, segment);
        offset += segment.length;
      }

      final stream = _recognizer!.createStream();
      stream.acceptWaveform(samples: allSpeech, sampleRate: sampleRate);
      _recognizer!.decode(stream);
      final result = _recognizer!.getResult(stream);
      stream.free();

      final durationMs = (samples.length / sampleRate * 1000).round();
      _setState(const SttReady());
      return SttResult(text: result.text.trim(), durationMs: durationMs);
    } catch (e) {
      _setState(SttError(failure: SttFailed(error: e.toString())));
      rethrow;
    }
  }

  // ------------------------------------------------------------------
  // Cleanup
  // ------------------------------------------------------------------

  /// Releases all resources. Unusable after this call.
  Future<void> dispose() async {
    await unloadModel();
    await _stateController.close();
  }

  // ------------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------------

  void _setState(SttState next) {
    _state = next;
    if (!_stateController.isClosed) {
      _stateController.add(next);
    }
  }

  void _ensureReady() {
    if (_recognizer == null) {
      throw StateError('Whisper model not loaded');
    }
  }
}
