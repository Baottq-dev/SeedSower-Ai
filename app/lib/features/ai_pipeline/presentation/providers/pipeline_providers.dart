import 'dart:async' show unawaited;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seedsower_ai/core/constants/app_constants.dart';
import 'package:seedsower_ai/core/constants/model_manifest.dart';
import 'package:seedsower_ai/core/safety/content_filter.dart';
import 'package:seedsower_ai/core/safety/prompt_guard.dart';
import 'package:seedsower_ai/core/utils/device_info.dart';
import 'package:seedsower_ai/core/utils/device_info_provider.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/repositories/cloud_slm_repository.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/repositories/hybrid_slm_repository.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/repositories/slm_repository_impl.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/repositories/stt_repository_impl.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/repositories/tts_repository_impl.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/audio_recorder_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/cloud_llm_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/conversation_pipeline.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/kokoro_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/llama_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/piper_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/model_manager.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/whisper_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/pipeline_phase.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/slm_repository.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/stt_repository.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/tts_repository.dart';
import 'package:seedsower_ai/features/memory/presentation/providers/memory_providers.dart';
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

final piperServiceProvider = Provider<PiperService>((ref) {
  return PiperService();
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
// Cloud LLM (multi-provider)
// ---------------------------------------------------------------------------

final cloudLlmServiceProvider = Provider<CloudLlmService>((ref) {
  final providers = <CloudLlmProvider>[
    if (AppConstants.geminiApiKey.isNotEmpty)
      const CloudLlmProvider(
        name: 'gemini',
        baseUrl:
            'https://generativelanguage.googleapis.com/v1beta/openai/chat/completions',
        apiKey: AppConstants.geminiApiKey,
        model: 'gemini-2.5-flash-lite',
      ),
    if (AppConstants.groqApiKey.isNotEmpty)
      const CloudLlmProvider(
        name: 'groq',
        baseUrl: 'https://api.groq.com/openai/v1/chat/completions',
        apiKey: AppConstants.groqApiKey,
        model: 'llama-3.3-70b-versatile',
      ),
    if (AppConstants.openRouterApiKey.isNotEmpty) ...[
      const CloudLlmProvider(
        name: 'openrouter-qwen',
        baseUrl: 'https://openrouter.ai/api/v1/chat/completions',
        apiKey: AppConstants.openRouterApiKey,
        model: 'qwen/qwen3-next-80b-a3b-instruct:free',
        extraHeaders: {'HTTP-Referer': 'https://seedsower.ai'},
      ),
      const CloudLlmProvider(
        name: 'openrouter-llama',
        baseUrl: 'https://openrouter.ai/api/v1/chat/completions',
        apiKey: AppConstants.openRouterApiKey,
        model: 'meta-llama/llama-3.3-70b-instruct:free',
        extraHeaders: {'HTTP-Referer': 'https://seedsower.ai'},
      ),
    ],
  ];

  final dio = Dio(BaseOptions(
    connectTimeout: AppConstants.cloudConnectTimeout,
    receiveTimeout: AppConstants.cloudReceiveTimeout,
  ));

  return CloudLlmService(dio: dio, providers: providers);
});

final cloudSlmRepositoryProvider = Provider<CloudSlmRepository>((ref) {
  return CloudSlmRepository(
    cloudLlmService: ref.watch(cloudLlmServiceProvider),
  );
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
  final cloudService = ref.read(cloudLlmServiceProvider);
  final hasCloud = cloudService.providers.isNotEmpty;

  // Local fallback always uses the lightweight model (cloud keys always configured)
  final manifest = getManifestForTier(tier);
  final localRepository = SlmRepositoryImpl(
    llamaService: ref.watch(llamaServiceProvider),
    storageService: ref.watch(storageServiceProvider),
    deviceTier: tier,
    slmModelOverride: manifest.cloudFallbackSlmModel,
  );

  // No cloud providers configured → local-only (should not happen in practice)
  if (!hasCloud) {
    return localRepository;
  }

  // Hybrid: cloud when online, local fallback
  return HybridSlmRepository(
    cloudRepository: ref.watch(cloudSlmRepositoryProvider),
    localRepository: localRepository,
    connectivityService: ref.watch(connectivityServiceProvider),
  );
});

final ttsRepositoryProvider = Provider<TtsRepository>((ref) {
  final tier = ref.read(deviceMemoryInfoProvider).value?.tier ??
      DeviceTier.tier1Standard;
  return TtsRepositoryImpl(
    kokoroService: ref.watch(kokoroServiceProvider),
    piperService: ref.watch(piperServiceProvider),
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
    memoryRepository: ref.watch(memoryRepositoryProvider),
    memoryInjector: ref.watch(memoryInjectorProvider),
  );
  ref.onDispose(() => unawaited(pipeline.dispose()));
  return pipeline;
});

// ---------------------------------------------------------------------------
// Pipeline phase (for UI loading indicators)
// ---------------------------------------------------------------------------

/// Current [PipelinePhase] of the [ModelManager]. The manager's internal
/// stream is broadcast (no replay), so we yield the current phase first to
/// avoid a transient `AsyncLoading` when a subscriber arrives after SLM
/// transitions have already started.
final pipelinePhaseProvider = StreamProvider<PipelinePhase>((ref) async* {
  final manager = ref.watch(modelManagerProvider);
  yield manager.phase;
  yield* manager.phaseStream;
});

PipelinePhase _currentPhase(Ref ref) {
  final async = ref.watch(pipelinePhaseProvider);
  return async.value ?? ref.read(modelManagerProvider).phase;
}

/// Convenience: `true` when the SLM is loaded (alone or with TTS).
final slmReadyProvider = Provider<bool>((ref) {
  final phase = _currentPhase(ref);
  return phase is PipelineSlmReady || phase is PipelineSlmTtsReady;
});

/// Convenience: `true` when the SLM is currently loading (preload in progress).
final slmLoadingProvider = Provider<bool>((ref) {
  final phase = _currentPhase(ref);
  return phase is PipelineSlmLoading;
});

/// Kicks off an SLM preload in the background. Safe to call multiple times —
/// [ModelManager] no-ops if already at [ModelManagerTarget.slmReady], and we
/// skip the call entirely if a transition is already in progress.
///
/// Call `ref.read(slmWarmupProvider)` once (e.g. from a shell's `initState`)
/// to start warming the model while the user is on the Farm/Missions tab,
/// so turn 1 on the Chat tab feels instant.
final slmWarmupProvider = Provider<void>((ref) {
  final manager = ref.read(modelManagerProvider);
  final phase = manager.phase;
  if (manager.isTransitioning) return;
  if (phase is PipelineSlmReady || phase is PipelineSlmTtsReady) return;
  unawaited(
    manager.transitionTo(ModelManagerTarget.slmReady),
  );
});
