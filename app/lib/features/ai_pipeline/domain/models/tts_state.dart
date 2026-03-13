import 'package:seedsower_ai/core/error/failures.dart';

/// State machine for [KokoroService] / TTS pipeline.
sealed class TtsState {
  const TtsState();
}

/// TTS model is not loaded.
final class TtsNotLoaded extends TtsState {
  const TtsNotLoaded();
}

/// TTS model is being loaded.
final class TtsLoading extends TtsState {
  const TtsLoading();
}

/// TTS model is loaded and ready to synthesize.
final class TtsReady extends TtsState {
  const TtsReady();
}

/// TTS is synthesizing speech.
final class TtsSynthesizing extends TtsState {
  const TtsSynthesizing();
}

/// TTS audio is playing back.
final class TtsPlaying extends TtsState {
  const TtsPlaying();
}

/// TTS encountered an error.
final class TtsError extends TtsState {
  const TtsError({required this.failure});
  final PipelineFailure failure;
}
