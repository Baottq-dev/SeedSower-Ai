import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:seedsower_ai/app.dart';
import 'package:seedsower_ai/core/safety/content_filter.dart';
import 'package:seedsower_ai/core/safety/prompt_guard.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/conversation_pipeline.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/model_manager.dart';
import 'package:seedsower_ai/features/ai_pipeline/presentation/providers/pipeline_providers.dart';
import 'package:seedsower_ai/features/conversation/presentation/providers/chat_provider.dart';

import 'fake_repositories.dart';

/// Tạo app thật nhưng với các fake dependencies.
///
/// Cách dùng trong integration test:
/// ```dart
/// await tester.pumpWidget(buildTestApp());
/// await tester.pumpAndSettle();
/// ```
///
/// Điều này cho phép test toàn bộ navigation, UI, state management
/// mà không cần model AI thật.
Widget buildTestApp() {
  final fakeStt = FakeSttRepository();
  final fakeSlm = FakeSlmRepository();
  final fakeTts = FakeTtsRepository();

  // Tạo real ConversationPipeline nhưng dùng fake repositories
  // → pipeline hoạt động đúng nhưng AI trả lời ngay lập tức
  final pipeline = ConversationPipeline(
    modelManager: ModelManager(
      sttRepository: fakeStt,
      slmRepository: fakeSlm,
      ttsRepository: fakeTts,
    ),
    sttRepository: fakeStt,
    slmRepository: fakeSlm,
    ttsRepository: fakeTts,
    contentFilter: ContentFilter(),
    promptGuard: PromptGuard(),
  );

  return ProviderScope(
    overrides: [
      // Override pipeline provider với instance dùng fake repos
      conversationPipelineProvider.overrideWithValue(pipeline),
      // Override AudioPlayer factory để tránh lỗi audio trên thiết bị test
      audioPlayerFactoryProvider.overrideWithValue(_createFakeAudioPlayer),
    ],
    child: const SeedSowerApp(),
  );
}

// ---------------------------------------------------------------------------
// Fake AudioPlayer
// ---------------------------------------------------------------------------

/// Factory function trả về fake AudioPlayer.
AudioPlayer _createFakeAudioPlayer() => _FakeAudioPlayer();

/// AudioPlayer không làm gì — tránh lỗi "no audio output" khi chạy test.
class _FakeAudioPlayer extends Mock implements AudioPlayer {
  @override
  Future<Duration?> setFilePath(
    String filePath, {
    dynamic tag,
    Duration? initialPosition,
    bool preload = true,
  }) async =>
      null;

  @override
  Future<void> play() async {}

  @override
  Future<void> dispose() async {}
}
