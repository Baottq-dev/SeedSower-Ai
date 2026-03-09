import 'dart:async';

import 'package:llamadart/llamadart.dart';
import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/slm_state.dart';

/// Wraps [LlamaEngine] + [ChatSession] for on-device SLM inference.
///
/// Manages model lifecycle (load / unload), exposes a streaming chat
/// interface, and strips residual `<think>` blocks from Qwen3 output.
class LlamaService {
  /// Creates a [LlamaService].
  ///
  /// Pass a custom [engine] for testing; otherwise one is created lazily
  /// on [loadModel].
  LlamaService({LlamaEngine? engine}) : _engine = engine;

  LlamaEngine? _engine;
  ChatSession? _session;

  final _stateController = StreamController<SlmState>.broadcast();

  SlmState _state = const SlmNotLoaded();

  /// Current state.
  SlmState get state => _state;

  /// Broadcast stream of state changes.
  Stream<SlmState> get stateStream => _stateController.stream;

  // ------------------------------------------------------------------
  // Model lifecycle
  // ------------------------------------------------------------------

  /// Loads a GGUF model from [modelPath].
  ///
  /// [contextSize] maps to llama.cpp `n_ctx`.
  /// [gpuLayers] controls GPU offloading (0 = CPU only).
  /// [batchSize] is the prompt evaluation batch size.
  Future<void> loadModel(
    String modelPath, {
    int contextSize = 4096,
    int gpuLayers = 0,
    int batchSize = 512,
  }) async {
    _setState(const SlmLoading());
    try {
      _engine ??= LlamaEngine(LlamaBackend());
      await _engine!.loadModel(
        modelPath,
        modelParams: ModelParams(
          contextSize: contextSize,
          gpuLayers: gpuLayers,
          batchSize: batchSize,
        ),
      );
      _session = null; // reset any previous session
      _setState(const SlmReady());
    } on LlamaException catch (e) {
      _setState(SlmError(failure: SlmFailed(error: e.message)));
      rethrow;
    } catch (e) {
      _setState(SlmError(failure: SlmFailed(error: e.toString())));
      rethrow;
    }
  }

  /// Unloads the current model and frees native memory.
  Future<void> unloadModel() async {
    _session = null;
    if (_engine != null) {
      await _engine!.unloadModel();
    }
    _setState(const SlmNotLoaded());
  }

  // ------------------------------------------------------------------
  // Generation
  // ------------------------------------------------------------------

  /// Streams generated tokens for a single-turn [prompt].
  ///
  /// No conversation history is maintained.  Useful for one-shot tasks
  /// like grammar correction.
  Stream<String> generateStream(
    String prompt, {
    String? systemPrompt,
    double temperature = 0.7,
    int maxTokens = 512,
    double topP = 0.95,
    List<String>? stopSequences,
  }) async* {
    _ensureReady();
    _setState(const SlmGenerating(tokensGenerated: 0));

    final messages = <LlamaChatMessage>[
      if (systemPrompt != null)
        LlamaChatMessage.fromText(
          role: LlamaChatRole.system,
          text: systemPrompt,
        ),
      LlamaChatMessage.fromText(role: LlamaChatRole.user, text: prompt),
    ];

    final params = GenerationParams(
      temp: temperature,
      maxTokens: maxTokens,
      topP: topP,
      stopSequences: stopSequences ?? const [],
    );

    var tokenCount = 0;
    try {
      await for (final chunk in _engine!.create(
        messages,
        params: params,
        enableThinking: false,
      )) {
        final content = chunk.choices.first.delta.content;
        if (content != null && content.isNotEmpty) {
          tokenCount++;
          _setState(SlmGenerating(tokensGenerated: tokenCount));
          yield content;
        }
      }
      _setState(const SlmReady());
    } on LlamaException catch (e) {
      _setState(SlmError(failure: SlmFailed(error: e.message)));
      rethrow;
    } catch (e) {
      _setState(SlmError(failure: SlmFailed(error: e.toString())));
      rethrow;
    }
  }

  /// Multi-turn chat that accumulates history via [ChatSession].
  ///
  /// The [systemPrompt] is only applied when creating a new session or
  /// when it differs from the current one.
  Stream<String> chat(
    String userMessage, {
    String? systemPrompt,
    double temperature = 0.7,
    int maxTokens = 512,
  }) async* {
    _ensureReady();
    _setState(const SlmGenerating(tokensGenerated: 0));

    _session ??= ChatSession(_engine!);
    if (systemPrompt != null) {
      _session!.systemPrompt = systemPrompt;
    }

    final params = GenerationParams(
      temp: temperature,
      maxTokens: maxTokens,
    );

    var tokenCount = 0;
    final buffer = StringBuffer();
    try {
      await for (final chunk in _session!.create(
        [LlamaTextContent(userMessage)],
        params: params,
        enableThinking: false,
      )) {
        final content = chunk.choices.first.delta.content;
        if (content != null && content.isNotEmpty) {
          tokenCount++;
          _setState(SlmGenerating(tokensGenerated: tokenCount));
          buffer.write(content);
          yield content;
        }
      }
      _setState(const SlmReady());
    } on LlamaException catch (e) {
      _setState(SlmError(failure: SlmFailed(error: e.message)));
      rethrow;
    } catch (e) {
      _setState(SlmError(failure: SlmFailed(error: e.toString())));
      rethrow;
    }
  }

  /// Clears conversation history while keeping the model loaded.
  void resetChatHistory() {
    _session?.reset();
  }

  // ------------------------------------------------------------------
  // Cleanup
  // ------------------------------------------------------------------

  /// Releases all resources.  The service is unusable after this call.
  Future<void> dispose() async {
    _session = null;
    if (_engine != null) {
      await _engine!.dispose();
      _engine = null;
    }
    _setState(const SlmNotLoaded());
    await _stateController.close();
  }

  // ------------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------------

  void _setState(SlmState next) {
    _state = next;
    if (!_stateController.isClosed) {
      _stateController.add(next);
    }
  }

  void _ensureReady() {
    if (_engine == null || !_engine!.isReady) {
      throw LlamaStateException('Model not loaded');
    }
  }

  /// Strips residual `<think>…</think>` blocks that may leak through
  /// even with `enableThinking: false`.
  static String stripThinkingBlocks(String text) {
    return text.replaceAll(RegExp(r'<think>[\s\S]*?</think>'), '').trim();
  }
}
