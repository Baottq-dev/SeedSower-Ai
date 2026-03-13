import 'dart:typed_data';

import 'package:seedsower_ai/features/ai_pipeline/domain/models/tts_state.dart';

/// Abstract TTS repository interface.
abstract class TtsRepository {
  TtsState get state;
  Stream<TtsState> get stateStream;

  Future<void> loadModel();
  Future<void> unloadModel();

  /// Synthesize [text] to PCM samples and sample rate.
  (Float32List samples, int sampleRate) synthesize(
    String text, {
    int speakerId,
    double speed,
  });

  /// Synthesize [text] and write to [outputPath] as WAV.
  Future<String> synthesizeToFile(
    String text, {
    int speakerId,
    double speed,
    required String outputPath,
  });

  int get numSpeakers;
  int get sampleRate;

  Future<void> dispose();
}
