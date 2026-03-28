import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:seedsower_ai/core/di/providers.dart';
import 'package:seedsower_ai/database/app_database.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/conversation_pipeline.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/conversation_turn_event.dart';
import 'package:seedsower_ai/features/ai_pipeline/presentation/providers/pipeline_providers.dart';
import 'package:seedsower_ai/features/conversation/presentation/providers/chat_provider.dart';
import 'package:seedsower_ai/features/conversation/presentation/screens/chat_screen.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

class MockConversationPipeline extends Mock implements ConversationPipeline {}

class MockAudioPlayer extends Mock implements AudioPlayer {}

void main() {
  late MockConversationPipeline mockPipeline;
  late MockAudioPlayer mockPlayer;
  late StreamController<ConversationTurnEvent> eventController;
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
    when(() => mockPlayer.dispose()).thenAnswer((_) async {});
  });

  tearDown(() async {
    await eventController.close();
    await db.close();
  });

  Widget buildApp() {
    return ProviderScope(
      overrides: [
        conversationPipelineProvider.overrideWithValue(mockPipeline),
        audioPlayerFactoryProvider.overrideWithValue(() => mockPlayer),
        appDatabaseProvider.overrideWithValue(db),
      ],
      child: const MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: ChatScreen(),
      ),
    );
  }

  testWidgets('shows empty state when no messages', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.chat_bubble_outline), findsOneWidget);
    // AppBar title is l10n.homeTitle (English: "English Farm", Vi: "Nông trại Tiếng Anh").
    expect(find.byType(AppBar), findsOneWidget);
  });

  testWidgets('shows message list after sending text', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Hello teacher');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    expect(find.text('Hello teacher'), findsOneWidget);
    verify(() => mockPipeline.sendText('Hello teacher')).called(1);
  });

  testWidgets('shows AI message after TurnGenerated event', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    eventController.add(const TurnGenerated(
      fullResponse: 'Good morning!',
      wasFiltered: false,
    ));
    await tester.pumpAndSettle();

    expect(find.text('Good morning!'), findsOneWidget);
  });

  testWidgets('reset button shows confirmation dialog', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pumpAndSettle();

    expect(find.text('Clear conversation history?'), findsOneWidget);
  });

  testWidgets('confirms reset clears conversation', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    // Add a message.
    await tester.enterText(find.byType(TextField), 'Hi');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
    expect(find.text('Hi'), findsOneWidget);

    // Open reset dialog and confirm.
    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Reset'));
    await tester.pumpAndSettle();

    // Message list should be gone, empty state returns.
    expect(find.byIcon(Icons.chat_bubble_outline), findsOneWidget);
    verify(() => mockPipeline.resetConversation()).called(1);
  });

  testWidgets('input area is disabled when phase is ChatThinking', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    eventController.add(const TurnGenerating(tokensSoFar: 'Hello'));
    // Use pump() not pumpAndSettle() — CircularProgressIndicator animates indefinitely.
    await tester.pump();
    await tester.pump();

    final tf = tester.widget<TextField>(find.byType(TextField));
    expect(tf.enabled, isFalse);
  });
}
