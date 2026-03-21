import 'dart:async';
import 'dart:typed_data';

import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/tts_state.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

/// Wraps sherpa_onnx [sherpa.OfflineTts] for Kokoro TTS synthesis.
///
/// [sherpa.initBindings] must be called once before instantiating this class
/// (typically at app start). In tests, native bindings cannot be loaded so
/// only the state machine logic is exercised.
class KokoroService {
  KokoroService({sherpa.OfflineTts? tts}) : _injectedTts = tts;

  final sherpa.OfflineTts? _injectedTts;
  sherpa.OfflineTts? _tts;

  TtsState _state = const TtsNotLoaded();
  final StreamController<TtsState> _stateController =
      StreamController<TtsState>.broadcast();

  TtsState get state => _state;
  Stream<TtsState> get stateStream => _stateController.stream;

  void _setState(TtsState s) {
    _state = s;
    if (!_stateController.isClosed) _stateController.add(s);
  }

  /// Load Kokoro model from extracted archive directory.
  ///
  /// [modelPath]    — path to `model.int8.onnx` or `model.onnx`
  /// [voicesPath]   — path to `voices.bin`
  /// [tokensPath]   — path to `tokens.txt`
  /// [dataDirPath]  — path to `espeak-ng-data/` directory
  Future<void> loadModel({
    required String modelPath,
    required String voicesPath,
    required String tokensPath,
    required String dataDirPath,
    int numThreads = 2,
  }) async {
    _setState(const TtsLoading());
    try {
      if (_injectedTts != null) {
        _tts = _injectedTts;
      } else {
        final kokoroConfig = sherpa.OfflineTtsKokoroModelConfig(
          model: modelPath,
          voices: voicesPath,
          tokens: tokensPath,
          dataDir: dataDirPath,
        );
        final modelConfig = sherpa.OfflineTtsModelConfig(
          kokoro: kokoroConfig,
          numThreads: numThreads,
        );
        _tts = sherpa.OfflineTts(sherpa.OfflineTtsConfig(model: modelConfig));
      }
      _setState(const TtsReady());
    } catch (e) {
      _setState(TtsError(failure: TtsFailed(error: e.toString())));
      rethrow;
    }
  }

  /// Synthesize [text] to PCM samples.
  ///
  /// Returns a [GeneratedAudio] record with Float32 samples and sample rate.
  /// Throws [StateError] if model is not loaded.
  (Float32List samples, int sampleRate) synthesize(
    String text, {
    int speakerId = 0,
    double speed = 1.0,
  }) {
    if (_tts == null) {
      throw StateError('KokoroService: model not loaded');
    }
    _setState(const TtsSynthesizing());
    try {
      final audio = _tts!.generate(text: text, sid: speakerId, speed: speed);
      _setState(const TtsReady());
      return (audio.samples, audio.sampleRate);
    } catch (e) {
      _setState(TtsError(failure: TtsFailed(error: e.toString())));
      rethrow;
    }
  }

  /// Synthesize [text] and write the result to [outputPath] as a WAV file.
  ///
  /// Returns the output file path. Throws [StateError] if model is not loaded.
  Future<String> synthesizeToFile(
    String text, {
    int speakerId = 0,
    double speed = 1.0,
    required String outputPath,
  }) async {
    final (samples, sampleRate) =
        synthesize(text, speakerId: speakerId, speed: speed);
    sherpa.writeWave(
      filename: outputPath,
      samples: samples,
      sampleRate: sampleRate,
    );
    return outputPath;
  }

  /// Number of built-in speakers (11 for kokoro-en-v0_19).
  /// Returns 0 if model is not loaded.
  int get numSpeakers => _tts?.numSpeakers ?? 0;

  /// Output sample rate (24000 Hz for Kokoro).
  /// Returns 0 if model is not loaded.
  int get sampleRate => _tts?.sampleRate ?? 0;

  Future<void> unloadModel() async {
    _tts?.free();
    _tts = null;
    _setState(const TtsNotLoaded());
  }

  Future<void> dispose() async {
    await unloadModel();
    await _stateController.close();
  }
}
