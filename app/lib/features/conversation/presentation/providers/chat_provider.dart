import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/conversation_turn_event.dart';
import 'package:seedsower_ai/features/ai_pipeline/presentation/providers/pipeline_providers.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_message.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_state.dart';
import 'package:seedsower_ai/features/memory/data/memory_repository.dart';
import 'package:seedsower_ai/features/memory/data/services/session_summarizer.dart';
import 'package:seedsower_ai/features/memory/domain/models/student_memory.dart';
import 'package:seedsower_ai/features/memory/presentation/providers/memory_providers.dart';

/// Factory for creating [AudioPlayer] instances (injectable for tests).
typedef AudioPlayerFactory = AudioPlayer Function();

/// Default factory that creates a real [AudioPlayer].
AudioPlayer _defaultAudioPlayerFactory() => AudioPlayer();

/// Provider to allow overriding the audio player factory in tests.
final audioPlayerFactoryProvider = Provider<AudioPlayerFactory>((ref) {
  return _defaultAudioPlayerFactory;
});

/// Manages the chat conversation state.
///
/// Delegates AI processing to [ConversationPipeline] and translates
/// [ConversationTurnEvent]s into [ChatViewState] updates.
class ChatNotifier extends Notifier<ChatViewState> {
  StreamSubscription<ConversationTurnEvent>? _subscription;
  AudioPlayer? _player;
  int _messageCounter = 0;
  int _turnCount = 0;

  /// Eagerly captured in [build] so they're available inside [ref.onDispose]
  /// (where [ref.read] is forbidden).
  late MemoryRepository _memoryRepo;
  late DeterministicSummarizer _summarizer;

  /// Handle for the active memory session. Null until the first student
  /// interaction (lazy start so opening the Chat tab alone doesn't create a
  /// session row).
  SessionHandle? _sessionHandle;

  /// Accumulates student utterances for keyword extraction on session end.
  final List<String> _studentUtterances = [];

  @override
  ChatViewState build() {
    final pipeline = ref.watch(conversationPipelineProvider);
    final createPlayer = ref.watch(audioPlayerFactoryProvider);
    _player = createPlayer();
    _memoryRepo = ref.read(memoryRepositoryProvider);
    _summarizer = ref.read(sessionSummarizerProvider);

    _subscription = pipeline.turnEvents.listen(_handleEvent);

    ref.onDispose(() {
      _subscription?.cancel();
      _player?.dispose();
      _endSession();
    });

    return const ChatViewState();
  }

  /// Send a text message (skip STT).
  Future<void> sendText(String text) async {
    if (text.trim().isEmpty) return;

    final trimmed = text.trim();

    // Lazy-start session on first interaction.
    await _ensureSession();

    _studentUtterances.add(trimmed);
    _turnCount++;

    // Add student message immediately.
    _addMessage(StudentMessage(
      id: _nextId(),
      text: trimmed,
      timestamp: DateTime.now(),
    ));

    final pipeline = ref.read(conversationPipelineProvider);
    await pipeline.sendText(trimmed);
  }

  /// Start voice recording.
  Future<void> startRecording() async {
    // Lazy-start session on first interaction.
    await _ensureSession();

    final pipeline = ref.read(conversationPipelineProvider);
    await pipeline.startRecording();
  }

  /// Stop recording and process through the pipeline.
  Future<void> stopRecording() async {
    final pipeline = ref.read(conversationPipelineProvider);
    await pipeline.stopAndProcess();
  }

  /// Play an AI audio response.
  Future<void> playAudio(String path) async {
    state = state.copyWith(phase: const ChatSpeaking());
    try {
      await _player?.setFilePath(path);
      await _player?.play();
    } finally {
      state = state.copyWith(phase: const ChatReady());
    }
  }

  /// Cancel the current operation.
  void cancel() {
    final pipeline = ref.read(conversationPipelineProvider);
    pipeline.cancel();
    state = state.copyWith(phase: const ChatReady(), clearPartial: true);
  }

  /// Reset the conversation history.
  void resetConversation() {
    _endSession();

    final pipeline = ref.read(conversationPipelineProvider);
    pipeline.resetConversation();
    _messageCounter = 0;
    _turnCount = 0;
    _studentUtterances.clear();
    state = const ChatViewState();
  }

  // ------------------------------------------------------------------
  // Event handling
  // ------------------------------------------------------------------

  void _handleEvent(ConversationTurnEvent event) {
    switch (event) {
      case TurnRecording():
        state = state.copyWith(phase: const ChatRecording());

      case TurnTranscribing():
        state = state.copyWith(phase: const ChatTranscribing());

      case TurnTranscribed(:final text):
        _studentUtterances.add(text);
        _turnCount++;
        _addMessage(StudentMessage(
          id: _nextId(),
          text: text,
          timestamp: DateTime.now(),
        ));

      case TurnGenerating(:final tokensSoFar):
        state = state.copyWith(
          phase: const ChatThinking(),
          partialAiResponse: tokensSoFar,
        );

      case TurnGenerated(:final fullResponse, :final wasFiltered):
        _addMessage(AiMessage(
          id: _nextId(),
          text: fullResponse,
          timestamp: DateTime.now(),
        ));
        state = state.copyWith(clearPartial: true);
        if (wasFiltered) {
          // Optionally notify UI that content was filtered.
        }

      case TurnSynthesizing():
        state = state.copyWith(phase: const ChatSpeaking());

      case TurnAudioReady(:final audioPath):
        // Update the last AI message with the audio path so the play button appears.
        // Audio is NOT auto-played — user taps the play button manually.
        final messages = List<ChatMessage>.of(state.messages);
        for (var i = messages.length - 1; i >= 0; i--) {
          if (messages[i] is AiMessage) {
            final msg = messages[i] as AiMessage;
            messages[i] = AiMessage(
              id: msg.id,
              text: msg.text,
              timestamp: msg.timestamp,
              audioPath: audioPath,
            );
            break;
          }
        }
        state = state.copyWith(messages: messages);

      case TurnComplete():
        state = state.copyWith(phase: const ChatReady());

      case TurnError(:final failure, :final phase):
        state = state.copyWith(
          phase: ChatError(failure: failure, phase: phase),
          clearPartial: true,
        );

      case TurnInjectionBlocked():
        _addMessage(SystemMessage(
          id: _nextId(),
          text: '',
          timestamp: DateTime.now(),
          kind: SystemMessageKind.injectionBlocked,
        ));
        state = state.copyWith(phase: const ChatReady());

      case TurnOutputFiltered():
        _addMessage(AiMessage(
          id: _nextId(),
          text: '',
          timestamp: DateTime.now(),
          isFiltered: true,
        ));
        state = state.copyWith(phase: const ChatReady(), clearPartial: true);
    }
  }

  // ------------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------------

  void _addMessage(ChatMessage message) {
    state = state.copyWith(
      messages: [...state.messages, message],
    );
  }

  String _nextId() {
    _messageCounter++;
    return 'msg_$_messageCounter';
  }

  // ------------------------------------------------------------------
  // Session lifecycle
  // ------------------------------------------------------------------

  /// Lazily starts a memory session row on first student interaction.
  Future<void> _ensureSession() async {
    if (_sessionHandle != null) return;
    try {
      _sessionHandle = await _memoryRepo.startSession(
        mode: SessionMode.freeChat,
      );
    } catch (_) {
      // Memory must never block the conversation.
    }
  }

  /// Ends the current session (if any), extracting topic keywords from
  /// accumulated student utterances. Fire-and-forget.
  void _endSession() {
    final handle = _sessionHandle;
    if (handle == null) return;
    _sessionHandle = null;

    final keywords = _summarizer.extractKeywords(_studentUtterances);
    final turns = _turnCount;

    // Intentionally not awaited — session write must never block dispose.
    unawaited(_endSessionSafe(handle, keywords, turns));
  }

  Future<void> _endSessionSafe(
    SessionHandle handle,
    List<String> keywords,
    int turns,
  ) async {
    try {
      await _memoryRepo.endSession(
        handle,
        topicKeywords: keywords,
        turnCount: turns,
      );
    } catch (_) {
      // Memory must never block the conversation.
    }
  }
}

final chatProvider =
    NotifierProvider<ChatNotifier, ChatViewState>(ChatNotifier.new);
