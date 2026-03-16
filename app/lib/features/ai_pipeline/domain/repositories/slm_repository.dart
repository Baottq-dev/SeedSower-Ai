import 'package:seedsower_ai/features/ai_pipeline/domain/models/slm_state.dart';

/// Abstract interface for the Small Language Model service.
///
/// Decouples business logic from the concrete [LlamaService] implementation
/// so that tests and future alternative backends can swap in easily.
abstract class SlmRepository {
  /// Current state of the SLM.
  SlmState get state;

  /// Broadcast stream of state changes.
  Stream<SlmState> get stateStream;

  /// Loads the SLM appropriate for the current device tier.
  Future<void> loadModel();

  /// Unloads the SLM and frees native memory.
  Future<void> unloadModel();

  /// Streams generated tokens for a single-turn prompt (no history).
  Stream<String> generateResponse(String prompt, {String? systemPrompt});

  /// Multi-turn chat with history management.
  ///
  /// If [systemPrompt] is provided, it overrides the default prompt for
  /// this and subsequent messages in the session.
  Stream<String> chat(String userMessage, {String? systemPrompt});

  /// Clears conversation history while keeping the model loaded.
  void resetChat();

  /// Releases all resources.
  Future<void> dispose();
}
