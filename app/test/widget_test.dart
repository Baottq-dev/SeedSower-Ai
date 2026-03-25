import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seedsower_ai/app.dart';

void main() {
  testWidgets('App launches without crashing', (tester) async {
    // Mock platform channel for device info
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('com.seedsower.seedsower_ai/device_info'),
      (call) async {
        if (call.method == 'getMemoryInfo') {
          return {
            'totalRam': 6 * 1024 * 1024 * 1024,
            'availableRam': 3 * 1024 * 1024 * 1024,
            'isLowMemory': false,
            'threshold': 200 * 1024 * 1024,
          };
        }
        return null;
      },
    );

    await tester.pumpWidget(
      const ProviderScope(child: SeedSowerApp()),
    );
    await tester.pumpAndSettle();

    // App should show onboarding download screen (initial route)
    expect(find.text('Tải mô hình AI'), findsOneWidget);
  });
}
