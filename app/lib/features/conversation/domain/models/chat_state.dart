import 'package:flutter/foundation.dart' show listEquals;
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
  const ChatRecording({required this.startedAt});
  final DateTime startedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatRecording && other.startedAt == startedAt);

  @override
  int get hashCode => startedAt.hashCode;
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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatError &&
          other.failure == failure &&
          other.phase == phase);

  @override
  int get hashCode => Object.hash(failure, phase);
}

/// Recording contained no speech — show a gentle retry prompt.
final class ChatSilenceDetected extends ChatPhase {
  const ChatSilenceDetected();
}

/// VisionService is analyzing a captured photo.
final class ChatProcessingVision extends ChatPhase {
  const ChatProcessingVision();
}

/// Immutable view state for [ChatScreen].
class ChatViewState {
  const ChatViewState({
    this.messages = const [],
    this.phase = const ChatReady(),
    this.partialAiResponse,
    this.activeSessionId,
  });

  /// All messages in the conversation.
  final List<ChatMessage> messages;

  /// Current processing phase.
  final ChatPhase phase;

  /// Growing AI response text during streaming (null when not streaming).
  final String? partialAiResponse;

  /// The DB session id currently loaded in the UI — used by the chat
  /// history drawer to highlight the active session. Null when starting
  /// fresh (no prior session loaded).
  final int? activeSessionId;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChatViewState &&
        listEquals(other.messages, messages) &&
        other.phase == phase &&
        other.partialAiResponse == partialAiResponse &&
        other.activeSessionId == activeSessionId;
  }

  @override
  int get hashCode => Object.hash(
        Object.hashAll(messages),
        phase,
        partialAiResponse,
        activeSessionId,
      );

  ChatViewState copyWith({
    List<ChatMessage>? messages,
    ChatPhase? phase,
    String? partialAiResponse,
    bool clearPartial = false,
    int? activeSessionId,
    bool clearActiveSession = false,
  }) {
    return ChatViewState(
      messages: messages ?? this.messages,
      phase: phase ?? this.phase,
      partialAiResponse:
          clearPartial ? null : (partialAiResponse ?? this.partialAiResponse),
      activeSessionId: clearActiveSession
          ? null
          : (activeSessionId ?? this.activeSessionId),
    );
  }
}
