import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:seedsower_ai/core/di/providers.dart';
import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/database/app_database.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/conversation_pipeline.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/conversation_turn_event.dart';
import 'package:seedsower_ai/features/ai_pipeline/presentation/providers/pipeline_providers.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_message.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_state.dart';
import 'package:seedsower_ai/features/conversation/presentation/providers/chat_provider.dart';

class MockConversationPipeline extends Mock implements ConversationPipeline {}

class MockAudioPlayer extends Mock implements AudioPlayer {}

void main() {
  late MockConversationPipeline mockPipeline;
  late MockAudioPlayer mockPlayer;
  late StreamController<ConversationTurnEvent> eventController;
  late ProviderContainer container;
  late AppDatabase db;

  setUp(() {
    mockPipeline = MockConversationPipeline();
    mockPlayer = MockAudioPlayer();
    eventController = StreamController<ConversationTurnEvent>.broadcast();
    db = AppDatabase.forTesting(NativeDatabase.memory());

    when(() => mockPipeline.turnEvents).thenAnswer((_) => eventController.stream);
    when(() => mockPipeline.sendText(any())).thenAnswer((_) async {});
    when(() => mockPipeline.startRecording()).thenAnswer((_) async {});
    when(() => mockPipeline.stopAndProcess()).thenAnswer((_) async {});
    when(() => mockPipeline.cancel()).thenReturn(null);
    when(() => mockPipeline.resetConversation()).thenReturn(null);

    when(() => mockPlayer.setFilePath(any())).thenAnswer((_) async => null);
    when(() => mockPlayer.play()).thenAnswer((_) async {});
    when(() => mockPlayer.stop()).thenAnswer((_) async {});
    when(() => mockPlayer.dispose()).thenAnswer((_) async {});

    container = ProviderContainer(
      overrides: [
        conversationPipelineProvider.overrideWithValue(mockPipeline),
        audioPlayerFactoryProvider.overrideWithValue(() => mockPlayer),
        appDatabaseProvider.overrideWithValue(db),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await eventController.close();
    await db.close();
  });

  ChatViewState readState() => container.read(chatProvider);
  ChatNotifier readNotifier() => container.read(chatProvider.notifier);

  test('initial state is ChatReady with empty messages', () {
    final state = readState();
    expect(state.phase, isA<ChatReady>());
    expect(state.messages, isEmpty);
    expect(state.partialAiResponse, isNull);
  });

  test('sendText adds StudentMessage and calls pipeline', () async {
    final notifier = readNotifier();
    await notifier.sendText('Hello teacher');

    final state = readState();
    expect(state.messages, hasLength(1));
    expect(state.messages.first, isA<StudentMessage>());
    expect(state.messages.first.text, 'Hello teacher');
    verify(() => mockPipeline.sendText('Hello teacher')).called(1);
  });

  test('sendText ignores whitespace-only text', () async {
    final notifier = readNotifier();
    await notifier.sendText('  ');

    expect(readState().messages, isEmpty);
    verifyNever(() => mockPipeline.sendText(any()));
  });

  test('TurnTranscribed adds StudentMessage', () async {
    readNotifier();

    eventController.add(const TurnTranscribed(text: 'I go school yesterday'));
    await Future<void>.delayed(Duration.zero);

    final state = readState();
    expect(state.messages, hasLength(1));
    expect(state.messages.first, isA<StudentMessage>());
    expect(state.messages.first.text, 'I go school yesterday');
  });

  test('TurnGenerating updates partialAiResponse and sets ChatThinking', () async {
    readNotifier();

    eventController.add(const TurnGenerating(tokensSoFar: 'Hello there'));
    await Future<void>.delayed(Duration.zero);

    final state = readState();
    expect(state.phase, isA<ChatThinking>());
    expect(state.partialAiResponse, 'Hello there');
  });

  test('TurnGenerated adds AiMessage and clears partial', () async {
    readNotifier();

    eventController.add(const TurnGenerating(tokensSoFar: 'Hello'));
    await Future<void>.delayed(Duration.zero);
    expect(readState().partialAiResponse, 'Hello');

    eventController.add(const TurnGenerated(
      fullResponse: 'Hello there!',
      wasFiltered: false,
      turnId: 1,
    ));
    await Future<void>.delayed(Duration.zero);

    final state = readState();
    expect(state.messages, hasLength(1));
    expect(state.messages.first, isA<AiMessage>());
    expect(state.messages.first.text, 'Hello there!');
    expect(state.partialAiResponse, isNull);
  });

  test('TurnError sets ChatError phase and clears partial', () async {
    readNotifier();

    eventController.add(const TurnError(
      failure: SlmFailed(error: 'Out of memory'),
      phase: 'slm',
    ));
    await Future<void>.delayed(Duration.zero);

    final state = readState();
    expect(state.phase, isA<ChatError>());
    final error = state.phase as ChatError;
    expect(error.failure, isA<SlmFailed>());
    expect(error.phase, 'slm');
    expect(state.partialAiResponse, isNull);
  });

  test('TurnInjectionBlocked adds SystemMessage and resets to ChatReady', () async {
    readNotifier();

    eventController.add(const TurnInjectionBlocked());
    await Future<void>.delayed(Duration.zero);

    final state = readState();
    expect(state.messages, hasLength(1));
    final msg = state.messages.first as SystemMessage;
    expect(msg.kind, SystemMessageKind.injectionBlocked);
    expect(msg.text, '');
    expect(state.phase, isA<ChatReady>());
  });

  test('newChat clears messages and calls pipeline', () async {
    final notifier = readNotifier();
    await notifier.sendText('Hello');
    expect(readState().messages, isNotEmpty);

    // Clear any previous resetConversation calls (auto-restore on build
    // may call loadSession → resetConversation before this point).
    clearInteractions(mockPipeline);

    notifier.newChat();

    expect(readState().messages, isEmpty);
    expect(readState().phase, isA<ChatReady>());
    verify(() => mockPipeline.resetConversation()).called(1);
  });
}
