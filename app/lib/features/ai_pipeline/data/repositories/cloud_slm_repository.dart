import 'dart:async';
import 'dart:developer' as dev;

import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/prompt_templates.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/cloud_llm_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/slm_state.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/slm_repository.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_message.dart';

/// Cloud-backed [SlmRepository] that delegates to [CloudLlmService].
///
/// Manages conversation history in-memory and streams tokens from cloud
/// providers. Model loading is a no-op since no local model is needed.
class CloudSlmRepository implements SlmRepository {
  CloudSlmRepository({required CloudLlmService cloudLlmService})
      : _cloudLlmService = cloudLlmService;

  final CloudLlmService _cloudLlmService;

  final _stateController = StreamController<SlmState>.broadcast();

  SlmState _state = const SlmNotLoaded();

  /// Conversation history in OpenAI format.
  final List<Map<String, String>> _history = [];

  /// Max history entries (each turn = 2 entries: user + assistant).
  static const int _maxHistoryEntries = 40; // 20 turns × 2

  @override
  SlmState get state => _state;

  @override
  Stream<SlmState> get stateStream => _stateController.stream;

  void _setState(SlmState newState) {
    _state = newState;
    if (!_stateController.isClosed) {
      _stateController.add(newState);
    }
  }

  @override
  Future<void> loadModel() async {
    // Cloud needs no model loading — instantly ready.
    _setState(const SlmReady());
    dev.log('[Cloud] Ready (no model to load)', name: 'seedsower.cloud');
  }

  @override
  Future<void> unloadModel() async {
    _history.clear();
    _setState(const SlmNotLoaded());
  }

  @override
  Stream<String> generateResponse(
    String prompt, {
    String? systemPrompt,
  }) async* {
    _setState(const SlmGenerating(tokensGenerated: 0));

    final messages = <Map<String, String>>[
      {
        'role': 'system',
        'content': systemPrompt ?? PromptTemplates.conversationRoleplay,
      },
      {'role': 'user', 'content': prompt},
    ];

    var tokenCount = 0;
    try {
      await for (final token in _cloudLlmService.chatStream(messages)) {
        tokenCount++;
        _setState(SlmGenerating(tokensGenerated: tokenCount));
        yield token;
      }
      _setState(const SlmReady());
    } on AllProvidersExhausted {
      _setState(
        const SlmError(
          failure: SlmFailed(error: 'All cloud providers rate limited'),
        ),
      );
      rethrow;
    } catch (e) {
      _setState(SlmError(failure: SlmFailed(error: e.toString())));
      rethrow;
    }
  }

  @override
  Stream<String> chat(String userMessage, {String? systemPrompt}) async* {
    _setState(const SlmGenerating(tokensGenerated: 0));

    // Ensure system prompt is at the start of history
    if (_history.isEmpty ||
        _history.first['role'] != 'system') {
      _history.insert(0, {
        'role': 'system',
        'content': systemPrompt ?? PromptTemplates.conversationRoleplay,
      });
    } else if (systemPrompt != null) {
      // Update system prompt if explicitly provided
      _history[0] = {'role': 'system', 'content': systemPrompt};
    }

    // Add user message
    _history.add({'role': 'user', 'content': userMessage});

    // Trim history if too long (keep system prompt + recent turns)
    _trimHistory();

    var tokenCount = 0;
    final responseBuffer = StringBuffer();

    try {
      await for (final token
          in _cloudLlmService.chatStream(_history)) {
        tokenCount++;
        responseBuffer.write(token);
        _setState(SlmGenerating(tokensGenerated: tokenCount));
        yield token;
      }

      // Store assistant response in history
      _history.add({
        'role': 'assistant',
        'content': responseBuffer.toString(),
      });

      _setState(const SlmReady());
    } on AllProvidersExhausted {
      // Remove the user message that failed
      _history.removeLast();
      _setState(
        const SlmError(
          failure: SlmFailed(error: 'All cloud providers rate limited'),
        ),
      );
      rethrow;
    } catch (e) {
      _history.removeLast();
      _setState(SlmError(failure: SlmFailed(error: e.toString())));
      rethrow;
    }
  }

  @override
  void resetChat() {
    _history.clear();
    dev.log('[Cloud] Chat history cleared', name: 'seedsower.cloud');
  }

  @override
  Future<void> seedHistory(List<ChatMessage> messages, {String? systemPrompt}) async {
    // Pre-populate the conversation history from a restored session.
    _history.clear();
    _history.add({
      'role': 'system',
      'content': systemPrompt ?? PromptTemplates.conversationRoleplay,
    });
    for (final msg in messages.take(20)) {
      if (msg is StudentMessage) {
        _history.add({'role': 'user', 'content': msg.text});
      } else if (msg is AiMessage) {
        _history.add({'role': 'assistant', 'content': msg.text});
      }
    }
    _trimHistory();
    dev.log(
      '[Cloud] History seeded with ${_history.length - 1} messages',
      name: 'seedsower.cloud',
    );
  }

  @override
  Future<void> dispose() async {
    _history.clear();
    _setState(const SlmNotLoaded());
    await _stateController.close();
  }

  /// Keeps the system prompt + last N entries of history.
  ///
  /// Always trims in user+assistant pairs to preserve the alternating
  /// role invariant required by OpenAI-compatible APIs.
  void _trimHistory() {
    if (_history.length <= _maxHistoryEntries + 1) return; // +1 for system

    final systemPrompt = _history.first;
    // Entries after system prompt
    final conversationEntries = _history.sublist(1);
    // Keep the last _maxHistoryEntries, but ensure we start on a user message
    var startIndex = conversationEntries.length - _maxHistoryEntries;
    // If we'd start on an assistant message, skip it to keep pairs intact
    if (startIndex < conversationEntries.length &&
        conversationEntries[startIndex]['role'] == 'assistant') {
      startIndex++;
    }
    final recentHistory = conversationEntries.sublist(startIndex);

    _history
      ..clear()
      ..add(systemPrompt)
      ..addAll(recentHistory);

    dev.log(
      '[Cloud] History trimmed to ${_history.length} entries',
      name: 'seedsower.cloud',
    );
  }
}
