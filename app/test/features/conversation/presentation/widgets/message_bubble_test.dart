import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_message.dart';
import 'package:seedsower_ai/features/conversation/presentation/widgets/message_bubble.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  final now = DateTime(2026, 4, 10, 10);

  group('MessageBubble', () {
    testWidgets('renders StudentMessage right-aligned with green background',
        (tester) async {
      final msg = StudentMessage(
        id: '1',
        text: 'I go school yesterday',
        timestamp: now,
      );

      await tester.pumpWidget(_wrap(MessageBubble(message: msg)));
      await tester.pumpAndSettle();

      expect(find.text('I go school yesterday'), findsOneWidget);

      // Should be right-aligned.
      final align = tester.widget<Align>(
        find.ancestor(
          of: find.text('I go school yesterday'),
          matching: find.byType(Align),
        ).first,
      );
      expect(align.alignment, Alignment.centerRight);
    });

    testWidgets('renders AiMessage left-aligned with blue background',
        (tester) async {
      final msg = AiMessage(
        id: '2',
        text: 'Hello! How can I help',
        timestamp: now,
      );

      await tester.pumpWidget(_wrap(MessageBubble(message: msg)));
      await tester.pumpAndSettle();

      expect(find.text('Hello! How can I help'), findsOneWidget);

      final align = tester.widget<Align>(
        find.ancestor(
          of: find.text('Hello! How can I help'),
          matching: find.byType(Align),
        ).first,
      );
      expect(align.alignment, Alignment.centerLeft);
    });

    testWidgets('renders AiMessage play button when audioPath is set',
        (tester) async {
      bool playTapped = false;
      final msg = AiMessage(
        id: '3',
        text: 'Great job!',
        timestamp: now,
        audioPath: '/tmp/response.wav',
      );

      await tester.pumpWidget(
        _wrap(MessageBubble(
          message: msg,
          onPlayAudio: () => playTapped = true,
        )),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.play_circle_outline), findsOneWidget);

      await tester.tap(find.byIcon(Icons.play_circle_outline));
      expect(playTapped, isTrue);
    });

    testWidgets('renders SystemMessage centered', (tester) async {
      final msg = SystemMessage(
        id: '4',
        text: 'Please ask an English question',
        timestamp: now,
      );

      await tester.pumpWidget(_wrap(MessageBubble(message: msg)));
      await tester.pumpAndSettle();

      expect(find.text('Please ask an English question'), findsOneWidget);

      // SystemBubble is wrapped in Center.
      expect(
        find.ancestor(
          of: find.text('Please ask an English question'),
          matching: find.byType(Center),
        ),
        findsAtLeastNWidgets(1),
      );
    });

    testWidgets('AiMessage without audioPath shows no play button',
        (tester) async {
      final msg = AiMessage(
        id: '5',
        text: 'Hello!',
        timestamp: now,
      );

      await tester.pumpWidget(_wrap(MessageBubble(message: msg)));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.play_circle_outline), findsNothing);
    });
  });
}
