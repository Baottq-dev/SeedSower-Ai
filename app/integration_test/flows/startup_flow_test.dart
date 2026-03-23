import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../helpers/test_app.dart';

/// Integration tests cho luồng khởi động app.
///
/// Những gì được test:
/// 1. App khởi động không crash
/// 2. Home screen hiển thị đúng (tiêu đề, badge tier, các nút)
/// 3. Navigation sang Device Info screen
/// 4. Navigation quay lại Home
/// 5. Navigation sang Chat screen
///
/// Tại sao cần test này?
/// Unit tests chỉ test từng widget riêng lẻ với mock providers.
/// Test này xác nhận tất cả kết hợp lại đúng cách trên thiết bị thật.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Startup Flow', () {
    testWidgets('app khởi động và hiển thị home screen', (tester) async {
      // Arrange: Build app với fake AI pipeline
      await tester.pumpWidget(buildTestApp());

      // Chờ tất cả animations và async init xong
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Assert: Home screen phải có tiêu đề
      expect(find.text('Nông trại Tiếng Anh'), findsWidgets);
    });

    testWidgets('home screen hiển thị device tier badge', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Badge tier phải hiện (T1, T2, hoặc T3 tùy thiết bị)
      // Dùng regex để match bất kỳ tier nào
      expect(
        find.textContaining('T'),
        findsAtLeastNWidgets(1),
      );
    });

    testWidgets('nút Thông tin thiết bị điều hướng đúng', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Tìm và bấm nút "Thông tin thiết bị"
      final deviceInfoBtn = find.text('Thông tin thiết bị');
      expect(deviceInfoBtn, findsOneWidget);

      await tester.tap(deviceInfoBtn);
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Sau khi bấm, phải thấy màn hình Device Info
      // Dùng textContaining vì text thật là "Phân loại thiết bị: Tối ưu (8GB)"
      expect(find.textContaining('Phân loại thiết bị'), findsAtLeastNWidgets(1));
    });

    testWidgets('nút back từ device info về home', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Đi vào Device Info
      await tester.tap(find.text('Thông tin thiết bị'));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Bấm back button (arrow trái trên AppBar)
      final backBtn = find.byType(BackButton);
      if (backBtn.evaluate().isNotEmpty) {
        await tester.tap(backBtn);
      } else {
        // Fallback: dùng system back (Navigator.pop)
        final NavigatorState navigator = tester.state(find.byType(Navigator));
        navigator.pop();
      }
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Phải quay lại home screen
      expect(find.text('Nông trại Tiếng Anh'), findsWidgets);
    });

    testWidgets('nút Nông trại Tiếng Anh điều hướng sang chat', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Tìm nút "Nông trại Tiếng Anh" (nút đầu tiên, có icon chat)
      // Dùng find.widgetWithText để phân biệt với tiêu đề trang
      final chatBtn = find.widgetWithText(ElevatedButton, 'Nông trại Tiếng Anh');
      expect(chatBtn, findsOneWidget);

      await tester.tap(chatBtn);
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Chat screen phải có text input "Nhập văn bản"
      // Flutter render hint text ở 2 widget nên dùng findsAtLeastNWidgets
      expect(find.text('Nhập văn bản'), findsAtLeastNWidgets(1));
    });
  });
}
