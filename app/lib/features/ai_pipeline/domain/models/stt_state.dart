import 'package:seedsower_ai/core/error/failures.dart';

/// State machine for the STT (Speech-to-Text) service.
sealed class SttState {
  const SttState();
}

/// Whisper model not loaded.
final class SttNotLoaded extends SttState {
  const SttNotLoaded();
}

/// Whisper model is loading from disk.
final class SttLoading extends SttState {
  const SttLoading();
}

/// Whisper model loaded, ready to transcribe.
final class SttReady extends SttState {
  const SttReady();
}

/// Microphone is actively recording.
final class SttListening extends SttState {
  const SttListening();
}

/// Audio captured, running Whisper inference.
final class SttProcessing extends SttState {
  const SttProcessing();
}

/// An error occurred.
final class SttError extends SttState {
  const SttError({required this.failure});
  final PipelineFailure failure;
}
