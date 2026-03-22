import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/conversation_turn_event.dart';
import 'package:seedsower_ai/features/ai_pipeline/presentation/providers/pipeline_providers.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_message.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_state.dart';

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

  @override
  ChatViewState build() {
    final pipeline = ref.watch(conversationPipelineProvider);
    final createPlayer = ref.watch(audioPlayerFactoryProvider);
    _player = createPlayer();

    _subscription = pipeline.turnEvents.listen(_handleEvent);

    ref.onDispose(() {
      _subscription?.cancel();
      _player?.dispose();
    });

    return const ChatViewState();
  }

  /// Send a text message (skip STT).
  Future<void> sendText(String text) async {
    if (text.trim().isEmpty) return;

    // Add student message immediately.
    _addMessage(StudentMessage(
      id: _nextId(),
      text: text.trim(),
      timestamp: DateTime.now(),
    ));

    final pipeline = ref.read(conversationPipelineProvider);
    await pipeline.sendText(text.trim());
  }

  /// Start voice recording.
  Future<void> startRecording() async {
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
    final pipeline = ref.read(conversationPipelineProvider);
    pipeline.resetConversation();
    _messageCounter = 0;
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
        // Update the last AI message with the audio path.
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
        // Auto-play the audio. unawaited: _handleEvent is a sync stream callback.
        // playAudio has its own finally block that resets phase to ChatReady.
        unawaited(playAudio(audioPath));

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
}

final chatProvider =
    NotifierProvider<ChatNotifier, ChatViewState>(ChatNotifier.new);
