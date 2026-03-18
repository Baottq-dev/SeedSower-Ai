import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_message.dart';

/// Current processing phase of the chat UI.
sealed class ChatPhase {
  const ChatPhase();
}

/// No conversation started yet.
final class ChatIdle extends ChatPhase {
  const ChatIdle();
}

/// Ready for user input.
final class ChatReady extends ChatPhase {
  const ChatReady();
}

/// Microphone is recording student speech.
final class ChatRecording extends ChatPhase {
  const ChatRecording();
}

/// STT is processing the recorded audio.
final class ChatTranscribing extends ChatPhase {
  const ChatTranscribing();
}

/// SLM is generating a response.
final class ChatThinking extends ChatPhase {
  const ChatThinking();
}

/// TTS audio is playing.
final class ChatSpeaking extends ChatPhase {
  const ChatSpeaking();
}

/// An error occurred during the pipeline.
final class ChatError extends ChatPhase {
  const ChatError({required this.failure, this.phase});
  final PipelineFailure failure;
  final String? phase;
}

/// Immutable view state for [ChatScreen].
class ChatViewState {
  const ChatViewState({
    this.messages = const [],
    this.phase = const ChatReady(),
    this.partialAiResponse,
  });

  /// All messages in the conversation.
  final List<ChatMessage> messages;

  /// Current processing phase.
  final ChatPhase phase;

  /// Growing AI response text during streaming (null when not streaming).
  final String? partialAiResponse;

  ChatViewState copyWith({
    List<ChatMessage>? messages,
    ChatPhase? phase,
    String? partialAiResponse,
    bool clearPartial = false,
  }) {
    return ChatViewState(
      messages: messages ?? this.messages,
      phase: phase ?? this.phase,
      partialAiResponse:
          clearPartial ? null : (partialAiResponse ?? this.partialAiResponse),
    );
  }
}
