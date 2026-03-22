import 'dart:async' show unawaited;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seedsower_ai/core/safety/content_filter.dart';
import 'package:seedsower_ai/core/safety/prompt_guard.dart';
import 'package:seedsower_ai/core/utils/device_info.dart';
import 'package:seedsower_ai/core/utils/device_info_provider.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/repositories/slm_repository_impl.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/repositories/stt_repository_impl.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/repositories/tts_repository_impl.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/audio_recorder_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/conversation_pipeline.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/kokoro_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/llama_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/model_manager.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/whisper_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/slm_repository.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/stt_repository.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/tts_repository.dart';
import 'package:seedsower_ai/features/onboarding/presentation/providers/model_download_provider.dart';

// ---------------------------------------------------------------------------
// AI Service instances
// ---------------------------------------------------------------------------

final whisperServiceProvider = Provider<WhisperService>((ref) {
  return WhisperService();
});

final llamaServiceProvider = Provider<LlamaService>((ref) {
  return LlamaService();
});

final kokoroServiceProvider = Provider<KokoroService>((ref) {
  return KokoroService();
});

final audioRecorderServiceProvider = Provider<AudioRecorderService>((ref) {
  return AudioRecorderService();
});

// ---------------------------------------------------------------------------
// Safety
// ---------------------------------------------------------------------------

final contentFilterProvider = Provider<ContentFilter>((ref) {
  return ContentFilter();
});

final promptGuardProvider = Provider<PromptGuard>((ref) {
  return PromptGuard();
});

// ---------------------------------------------------------------------------
// Repositories (depend on services + device tier)
// ---------------------------------------------------------------------------

final sttRepositoryProvider = Provider<SttRepository>((ref) {
  // Use ref.read: device tier is detected once at startup and does not change
  // at runtime. ref.watch would cause the pipeline to rebuild (and dispose
  // loaded models) if the async provider re-evaluates.
  final tier = ref.read(deviceMemoryInfoProvider).value?.tier ??
      DeviceTier.tier1Standard;
  return SttRepositoryImpl(
    whisperService: ref.watch(whisperServiceProvider),
    audioRecorderService: ref.watch(audioRecorderServiceProvider),
    storageService: ref.watch(storageServiceProvider),
    deviceTier: tier,
  );
});

final slmRepositoryProvider = Provider<SlmRepository>((ref) {
  final tier = ref.read(deviceMemoryInfoProvider).value?.tier ??
      DeviceTier.tier1Standard;
  return SlmRepositoryImpl(
    llamaService: ref.watch(llamaServiceProvider),
    storageService: ref.watch(storageServiceProvider),
    deviceTier: tier,
  );
});

final ttsRepositoryProvider = Provider<TtsRepository>((ref) {
  final tier = ref.read(deviceMemoryInfoProvider).value?.tier ??
      DeviceTier.tier1Standard;
  return TtsRepositoryImpl(
    kokoroService: ref.watch(kokoroServiceProvider),
    storageService: ref.watch(storageServiceProvider),
    deviceTier: tier,
  );
});

// ---------------------------------------------------------------------------
// Orchestration
// ---------------------------------------------------------------------------

final modelManagerProvider = Provider<ModelManager>((ref) {
  final manager = ModelManager(
    sttRepository: ref.watch(sttRepositoryProvider),
    slmRepository: ref.watch(slmRepositoryProvider),
    ttsRepository: ref.watch(ttsRepositoryProvider),
  );
  // ref.onDispose requires void Function() — use unawaited() to make the
  // async intent explicit and prevent Dart from silently discarding the Future.
  ref.onDispose(() => unawaited(manager.dispose()));
  return manager;
});

final conversationPipelineProvider = Provider<ConversationPipeline>((ref) {
  final pipeline = ConversationPipeline(
    modelManager: ref.watch(modelManagerProvider),
    sttRepository: ref.watch(sttRepositoryProvider),
    slmRepository: ref.watch(slmRepositoryProvider),
    ttsRepository: ref.watch(ttsRepositoryProvider),
    contentFilter: ref.watch(contentFilterProvider),
    promptGuard: ref.watch(promptGuardProvider),
  );
  ref.onDispose(() => unawaited(pipeline.dispose()));
  return pipeline;
});
