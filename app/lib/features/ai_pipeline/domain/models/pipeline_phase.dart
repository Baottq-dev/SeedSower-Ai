import 'package:seedsower_ai/core/error/failures.dart';

/// Which AI models are currently loaded in memory.
///
/// The [ModelManager] FSM transitions between these phases to ensure
/// only compatible models coexist (e.g., Kokoro can share RAM with Qwen,
/// but Whisper and Qwen cannot on a 6 GB device).
sealed class PipelinePhase {
  const PipelinePhase();
}

/// No models loaded.
final class PipelineIdle extends PipelinePhase {
  const PipelineIdle();
}

/// STT (Whisper) model is being loaded.
final class PipelineSttLoading extends PipelinePhase {
  const PipelineSttLoading();
}

/// STT (Whisper) model loaded and ready.
final class PipelineSttReady extends PipelinePhase {
  const PipelineSttReady();
}

/// SLM (Qwen) model is being loaded.
final class PipelineSlmLoading extends PipelinePhase {
  const PipelineSlmLoading();
}

/// SLM (Qwen) model loaded and ready.
final class PipelineSlmReady extends PipelinePhase {
  const PipelineSlmReady();
}

/// TTS (Kokoro) model is being loaded alongside SLM.
final class PipelineTtsLoading extends PipelinePhase {
  const PipelineTtsLoading();
}

/// SLM + TTS both loaded and ready.
final class PipelineSlmTtsReady extends PipelinePhase {
  const PipelineSlmTtsReady();
}

/// A model load or transition failed.
final class PipelineError extends PipelinePhase {
  const PipelineError({required this.failure, required this.lastStable});

  /// What went wrong.
  final PipelineFailure failure;

  /// The last stable phase before the error occurred, useful for recovery.
  final PipelinePhase lastStable;
}
