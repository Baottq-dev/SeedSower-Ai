import 'dart:async';
import 'dart:developer' as dev;
import 'dart:typed_data';

import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/tts_state.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

/// Wraps sherpa_onnx [sherpa.OfflineTts] for Kokoro TTS synthesis.
///
/// [sherpa.initBindings] must be called once before instantiating this class
/// (typically at app start). In tests, native bindings cannot be loaded so
/// only the state machine logic is exercised.
///
/// [loadModel] stores the config paths so that [TtsRepositoryImpl] can pass
/// them to a worker isolate for non-blocking synthesis. The model itself is
/// NOT kept resident in the main isolate — synthesis always runs in the
/// worker isolate to avoid blocking the Flutter UI thread.
class KokoroService {
  KokoroService({sherpa.OfflineTts? tts}) : _injectedTts = tts;

  final sherpa.OfflineTts? _injectedTts;

  /// Model config paths stored at [loadModel] time.
  /// Used by [TtsRepositoryImpl] to recreate the model inside a worker isolate.
  String? modelPath;
  String? voicesPath;
  String? tokensPath;
  String? dataDirPath;
  int numThreads = 4;
  bool _loaded = false;

  TtsState _state = const TtsNotLoaded();
  final StreamController<TtsState> _stateController =
      StreamController<TtsState>.broadcast();

  TtsState get state => _state;
  Stream<TtsState> get stateStream => _stateController.stream;
  bool get isLoaded => _loaded;

  void _setState(TtsState s) {
    _state = s;
    if (!_stateController.isClosed) _stateController.add(s);
  }

  /// Stores model config paths for later use by worker isolates.
  /// Does NOT load the model in the main isolate.
  Future<void> loadModel({
    required String modelPath,
    required String voicesPath,
    required String tokensPath,
    required String dataDirPath,
    int numThreads = 4,
  }) async {
    _setState(const TtsLoading());
    dev.log(
      '[Benchmark] TTS Kokoro config stored: threads=$numThreads',
      name: 'seedsower.benchmark',
    );
    try {
      if (_injectedTts != null) {
        _loaded = true;
      } else {
        this.modelPath = modelPath;
        this.voicesPath = voicesPath;
        this.tokensPath = tokensPath;
        this.dataDirPath = dataDirPath;
        this.numThreads = numThreads;
        _loaded = true;
      }
      _setState(const TtsReady());
    } catch (e) {
      _setState(TtsError(failure: TtsFailed(error: e.toString())));
      rethrow;
    }
  }

  /// Synchronous synthesis — only used in tests via injected [_injectedTts].
  /// In production, synthesis runs in a worker isolate via [TtsRepositoryImpl].
  (Float32List samples, int sampleRate) synthesize(
    String text, {
    int speakerId = 0,
    double speed = 1.0,
  }) {
    if (_injectedTts == null) {
      throw StateError('KokoroService.synthesize() is test-only. '
          'Use TtsRepositoryImpl.synthesizeToFile() in production.');
    }
    _setState(const TtsSynthesizing());
    try {
      final audio =
          _injectedTts!.generate(text: text, sid: speakerId, speed: speed);
      _setState(const TtsReady());
      return (audio.samples, audio.sampleRate);
    } catch (e) {
      _setState(TtsError(failure: TtsFailed(error: e.toString())));
      rethrow;
    }
  }

  int get numSpeakers => _injectedTts?.numSpeakers ?? 0;
  int get sampleRate => _injectedTts?.sampleRate ?? 0;

  Future<void> unloadModel() async {
    _loaded = false;
    modelPath = null;
    voicesPath = null;
    tokensPath = null;
    dataDirPath = null;
    _setState(const TtsNotLoaded());
  }

  Future<void> dispose() async {
    await unloadModel();
    await _stateController.close();
  }
}
