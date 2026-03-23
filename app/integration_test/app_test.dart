// Integration test entry point.
//
// Chạy toàn bộ integration tests:
//   flutter test integration_test/app_test.dart -d <device-id>
//
// Chạy riêng một flow:
//   flutter test integration_test/flows/startup_flow_test.dart -d <device-id>

import 'flows/chat_flow_test.dart' as chat;
import 'flows/startup_flow_test.dart' as startup;

void main() {
  startup.main();
  chat.main();
}
