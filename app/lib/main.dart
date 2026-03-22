import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seedsower_ai/app.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa_onnx;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  sherpa_onnx.initBindings();

  // Forward Flutter framework errors to the default presenter (debug) or
  // a future crash reporting service (release).
  FlutterError.onError = FlutterError.presentError;

  // Catch uncaught async errors and errors on non-UI isolates.
  WidgetsBinding.instance.platformDispatcher.onError =
      (Object error, StackTrace stack) {
    // TODO: forward to crash reporting (e.g. Firebase Crashlytics) in a later sprint.
    FlutterError.reportError(
      FlutterErrorDetails(exception: error, stack: stack),
    );
    return true;
  };

  // Replace the red screen with a friendly message in release builds.
  if (kReleaseMode) {
    ErrorWidget.builder = (_) => const _FriendlyErrorWidget();
  }

  runApp(
    const ProviderScope(
      child: SeedSowerApp(),
    ),
  );
}

/// Shown in place of the default red error screen in release mode.
class _FriendlyErrorWidget extends StatelessWidget {
  const _FriendlyErrorWidget();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Đã xảy ra lỗi. Vui lòng khởi động lại ứng dụng.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
