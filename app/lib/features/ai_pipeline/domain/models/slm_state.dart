import 'package:seedsower_ai/core/error/failures.dart';

/// State machine for the SLM (Small Language Model) service.
sealed class SlmState {
  const SlmState();
}

/// Model not loaded into memory.
final class SlmNotLoaded extends SlmState {
  const SlmNotLoaded();
}

/// Model is being loaded from disk.
final class SlmLoading extends SlmState {
  const SlmLoading();
}

/// Model loaded and ready to generate.
final class SlmReady extends SlmState {
  const SlmReady();
}

/// Model is actively generating tokens.
final class SlmGenerating extends SlmState {
  const SlmGenerating({required this.tokensGenerated});
  final int tokensGenerated;
}

/// Model encountered an error.
final class SlmError extends SlmState {
  const SlmError({required this.failure});
  final PipelineFailure failure;
}
