import 'package:seedsower_ai/features/ai_pipeline/domain/models/stt_result.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/stt_state.dart';

/// Abstract interface for the Speech-to-Text service.
abstract class SttRepository {
  /// Current state.
  SttState get state;

  /// Broadcast stream of state changes.
  Stream<SttState> get stateStream;

  /// Loads the STT model for the current device tier.
  Future<void> loadModel();

  /// Unloads the STT model and frees native memory.
  Future<void> unloadModel();

  /// Checks microphone permission.
  Future<bool> hasPermission();

  /// Records audio from the microphone and transcribes it.
  ///
  /// Returns the transcribed text or an empty [SttResult] on silence.
  Future<SttResult> recordAndTranscribe();

  /// Stops an in-progress recording early.
  Future<void> stopRecording();

  /// Transcribes the last recorded audio file.
  ///
  /// Should be called after [stopRecording] completes. Uses the WAV file
  /// captured during the previous [recordAndTranscribe] / [stopRecording]
  /// cycle. Returns an empty [SttResult] if no recording is available.
  Future<SttResult> transcribeLastRecording();

  /// Releases all resources.
  Future<void> dispose();
}
