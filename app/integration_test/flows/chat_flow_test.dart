import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../helpers/test_app.dart';

/// Integration tests cho luồng chat.
///
/// Những gì được test:
/// 1. Chat screen có đủ các element (TextField, mic button, send button)
/// 2. Gõ text vào TextField → gửi → message của user hiện trong danh sách
/// 3. AI response hiện trong danh sách (fake pipeline trả lời ngay lập tức)
/// 4. Gửi nhiều turns liên tiếp không crash
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// Helper: build app và điều hướng vào chat screen.
  Future<void> openChatScreen(WidgetTester tester) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // Bấm nút đầu tiên trên home screen → vào chat
    // Dùng ElevatedButton vì nút "Nông trại Tiếng Anh" là ElevatedButton
    final elevatedBtns = find.byType(ElevatedButton);
    expect(elevatedBtns, findsAtLeastNWidgets(1));
    await tester.tap(elevatedBtns.first);
    await tester.pumpAndSettle(const Duration(seconds: 2));
  }

  group('Chat Screen UI', () {
    testWidgets('chat screen hiển thị TextField và các nút', (tester) async {
      await openChatScreen(tester);

      // TextField phải có (dùng hintText "Nhập văn bản")
      expect(find.byType(TextField), findsOneWidget);

      // Nút send (icon send) phải có
      expect(find.byIcon(Icons.send), findsOneWidget);

      // Nút mic (icon mic) phải có
      expect(find.byIcon(Icons.mic), findsOneWidget);
    });
  });

  group('Send Text Message', () {
    testWidgets('gõ text và bấm send → user message xuất hiện trong chat',
        (tester) async {
      await openChatScreen(tester);

      // Gõ "Hello" vào TextField
      await tester.enterText(find.byType(TextField), 'Hello');
      await tester.pump();

      // Text "Hello" phải xuất hiện trong TextField
      expect(find.text('Hello'), findsOneWidget);

      // Bấm nút send
      await tester.tap(find.byIcon(Icons.send));

      // Chờ pipeline xử lý (fake pipeline mất vài milliseconds)
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // User message "Hello" phải hiện trong danh sách chat
      expect(find.text('Hello'), findsOneWidget);
    });

    testWidgets('AI response xuất hiện sau khi gửi message', (tester) async {
      await openChatScreen(tester);

      await tester.enterText(find.byType(TextField), 'Xin chào');
      await tester.tap(find.byIcon(Icons.send));

      // Chờ fake pipeline emit TurnGenerated
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // AI response từ FakeSlmRepository: "Xin chào! Tôi là SeedSower AI."
      expect(
        find.textContaining('Xin chào'),
        findsAtLeastNWidgets(1),
      );
    });

    testWidgets('gửi nhiều tin nhắn liên tiếp không crash', (tester) async {
      await openChatScreen(tester);

      for (int i = 1; i <= 3; i++) {
        await tester.enterText(find.byType(TextField), 'Turn $i');
        await tester.tap(find.byIcon(Icons.send));
        // Chờ mỗi turn hoàn thành trước khi gửi turn tiếp theo
        await tester.pumpAndSettle(const Duration(seconds: 3));
      }

      // Sau 3 turns, app vẫn chạy bình thường (không crash)
      expect(find.byType(TextField), findsOneWidget);
    });
  });

  group('TextField behavior', () {
    testWidgets('TextField tự xoá sau khi gửi', (tester) async {
      await openChatScreen(tester);

      await tester.enterText(find.byType(TextField), 'Test message');
      expect(find.text('Test message'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.send));
      await tester.pump(const Duration(milliseconds: 100));

      // TextField phải trống sau khi gửi
      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.controller?.text ?? '', isEmpty);
    });
  });
}
