import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seedsower_ai/core/constants/model_manifest.dart';
import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/features/onboarding/data/model_download_state.dart';
import 'package:seedsower_ai/features/onboarding/presentation/widgets/download_progress_card.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Wraps a widget in MaterialApp with localization for testing.
Widget _wrap(Widget child) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  group('DownloadProgressCard', () {
    testWidgets('shows model name and Waiting for ModelNotStarted',
        (tester) async {
      await tester.pumpWidget(_wrap(
        const DownloadProgressCard(
          modelType: AiModelType.stt,
          modelName: 'Whisper Small',
          status: ModelNotStarted(),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Whisper Small'), findsOneWidget);
      expect(find.text('Waiting'), findsOneWidget);
      // STT subtitle
      expect(find.text('Speech Recognition (STT)'), findsOneWidget);
    });

    testWidgets('shows progress bar and speed for ModelDownloading',
        (tester) async {
      await tester.pumpWidget(_wrap(
        const DownloadProgressCard(
          modelType: AiModelType.slm,
          modelName: 'Qwen3-4B',
          status: ModelDownloading(
            bytesDownloaded: 500 * 1024 * 1024,
            totalBytes: 2500 * 1024 * 1024,
            bytesPerSecond: 2 * 1024 * 1024,
          ),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Qwen3-4B'), findsOneWidget);
      expect(find.text('Downloading'), findsOneWidget);
      // Progress: 500/2500 MB
      expect(find.text('500/2500 MB'), findsOneWidget);
      // SLM subtitle
      expect(find.text('Language Model (SLM)'), findsOneWidget);
    });

    testWidgets('shows Complete status with check icon',
        (tester) async {
      await tester.pumpWidget(_wrap(
        const DownloadProgressCard(
          modelType: AiModelType.tts,
          modelName: 'Kokoro-82M',
          status: ModelComplete(),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Kokoro-82M'), findsOneWidget);
      expect(find.text('Complete'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      // TTS subtitle
      expect(find.text('Text to Speech (TTS)'), findsOneWidget);
    });

    testWidgets('shows Failed status with error icon', (tester) async {
      await tester.pumpWidget(_wrap(
        const DownloadProgressCard(
          modelType: AiModelType.stt,
          modelName: 'Whisper Small',
          status: ModelFailed(
            failure: NoConnection(),
            retriesLeft: 0,
          ),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Failed'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('shows Verifying status', (tester) async {
      await tester.pumpWidget(_wrap(
        const DownloadProgressCard(
          modelType: AiModelType.slm,
          modelName: 'Qwen3-4B',
          status: ModelVerifying(),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Verifying...'), findsOneWidget);
    });

    testWidgets('shows correct icons per model type', (tester) async {
      // STT = mic
      await tester.pumpWidget(_wrap(
        const DownloadProgressCard(
          modelType: AiModelType.stt,
          modelName: 'STT',
          status: ModelNotStarted(),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.mic), findsOneWidget);

      // SLM = psychology
      await tester.pumpWidget(_wrap(
        const DownloadProgressCard(
          modelType: AiModelType.slm,
          modelName: 'SLM',
          status: ModelNotStarted(),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.psychology), findsOneWidget);

      // TTS = volume_up
      await tester.pumpWidget(_wrap(
        const DownloadProgressCard(
          modelType: AiModelType.tts,
          modelName: 'TTS',
          status: ModelNotStarted(),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.volume_up), findsOneWidget);
    });
  });
}
