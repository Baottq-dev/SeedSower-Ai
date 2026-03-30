import 'package:seedsower_ai/core/error/failures.dart';

/// Events emitted by [ConversationPipeline] during a single conversation turn.
///
/// The UI listens to these to update loading indicators, message bubbles,
/// and audio playback.
sealed class ConversationTurnEvent {
  const ConversationTurnEvent();
}

/// Microphone is active, recording student speech.
final class TurnRecording extends ConversationTurnEvent {
  const TurnRecording();
}

/// Recording stopped, STT model loading / transcribing.
final class TurnTranscribing extends ConversationTurnEvent {
  const TurnTranscribing();
}

/// STT finished — student text is available.
final class TurnTranscribed extends ConversationTurnEvent {
  const TurnTranscribed({required this.text});
  final String text;
}

/// SLM is generating tokens. [tokensSoFar] grows with each chunk.
final class TurnGenerating extends ConversationTurnEvent {
  const TurnGenerating({required this.tokensSoFar});
  final String tokensSoFar;
}

/// SLM generation complete.
final class TurnGenerated extends ConversationTurnEvent {
  const TurnGenerated({
    required this.fullResponse,
    required this.wasFiltered,
    required this.turnId,
  });

  /// The final response text (after content filtering).
  final String fullResponse;

  /// True if the content filter modified or replaced the original output.
  final bool wasFiltered;

  /// Unique turn identifier. Matches the [TurnAudioReady.turnId] emitted
  /// when TTS finishes for this turn, allowing the UI to attach audio to
  /// the correct [AiMessage] even when multiple turns overlap.
  final int turnId;
}

/// TTS is synthesizing audio from the AI response.
final class TurnSynthesizing extends ConversationTurnEvent {
  const TurnSynthesizing();
}

/// TTS audio file is ready for playback.
///
/// When [isPartial] is true, this contains only the first segment of the
/// response (synthesised early for low-latency playback). A [TurnAudioFull]
/// event will follow once the complete audio is ready.
final class TurnAudioReady extends ConversationTurnEvent {
  const TurnAudioReady({
    required this.audioPath,
    required this.turnId,
    this.isPartial = false,
  });
  final String audioPath;

  /// Matches the [TurnGenerated.turnId] this audio belongs to.
  final int turnId;

  /// True when this is an early partial clip — a [TurnAudioFull] will follow.
  final bool isPartial;
}

/// The complete merged audio for a turn, emitted after [TurnAudioReady] when
/// the response was split into two parts for streaming synthesis.
///
/// The UI should update the message's audio path and persist it, but must NOT
/// auto-play (the partial clip is already playing or has just finished).
final class TurnAudioFull extends ConversationTurnEvent {
  const TurnAudioFull({required this.audioPath, required this.turnId});
  final String audioPath;

  /// Matches the [TurnGenerated.turnId] this audio belongs to.
  final int turnId;
}

/// The full turn (STT → SLM → TTS) completed successfully.
final class TurnComplete extends ConversationTurnEvent {
  const TurnComplete();
}

/// An error occurred during the turn.
final class TurnError extends ConversationTurnEvent {
  const TurnError({required this.failure, required this.phase});

  final PipelineFailure failure;

  /// Which phase failed: `'stt'`, `'slm'`, or `'tts'`.
  final String phase;
}

/// Student input was detected as a prompt injection attempt.
final class TurnInjectionBlocked extends ConversationTurnEvent {
  const TurnInjectionBlocked();
}

/// Recording contained no recognisable speech (silence / noise only).
///
/// Unlike [TurnError], this is not a failure — the user simply didn't speak.
/// The UI should show a gentle, non-alarming prompt to try again.
final class TurnSilenceDetected extends ConversationTurnEvent {
  const TurnSilenceDetected();
}

/// SLM output was fully blocked by the content filter.
///
/// The UI layer should display a localized fallback message (e.g. l10n.filteredFallback)
/// rather than empty text.
final class TurnOutputFiltered extends ConversationTurnEvent {
  const TurnOutputFiltered();
}
