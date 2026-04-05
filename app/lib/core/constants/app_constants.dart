import 'package:seedsower_ai/core/utils/device_info.dart';

/// App-wide constants: thresholds, timeouts, limits.
abstract final class AppConstants {
  // -- RAM thresholds (bytes) --
  // These are total device RAM values after OS overhead.
  // 6GB device reports ~5.5GB, 8GB ~7.5GB, 4GB ~3.5GB.
  static const int tier2MinRamBytes = 7 * 1024 * 1024 * 1024; // 7GB+
  static const int tier1MinRamBytes = 5 * 1024 * 1024 * 1024; // 5-7GB
  static const int tier3MinRamBytes = 3 * 1024 * 1024 * 1024; // 3-5GB
  // Below 3GB = unsupported

  /// Max 60% of available RAM for AI models.
  static const double ramSafetyThreshold = 0.60;

  // -- Timeouts --
  static const Duration modelLoadTimeout = Duration(minutes: 3);
  static const Duration sttTimeout = Duration(seconds: 10);
  static const Duration slmTimeout = Duration(seconds: 60);
  static const Duration ttsTimeout = Duration(seconds: 10);

  /// Delay between model unload and next load for GC.
  static const Duration gcDelayBetweenModels = Duration(milliseconds: 500);

  // -- Recording --
  static const int maxRecordingDurationSeconds = 30;

  // -- Conversation --
  static const int maxConversationTurns = 50;

  // -- Cloud LLM --
  static const Duration cloudConnectTimeout = Duration(seconds: 15);

  /// Timeout for first byte of SSE stream response from cloud provider.
  /// Note: With `ResponseType.stream`, Dio's receiveTimeout applies to the
  /// *first byte*, not the total stream duration. A slow LLM generating
  /// tokens across 90 seconds will not be timed out.
  static const Duration cloudReceiveTimeout = Duration(seconds: 90);

  /// Max tokens for cloud LLM response. Intentionally short for MVP —
  /// keeps responses concise (2-3 sentences) for child learners, reduces
  /// latency, and stays within free-tier limits. Tune during pilot testing
  /// with real students. Note: on-device SLM uses [slmDefaultMaxTokens] (80).
  static const int cloudMaxTokens = 150;

  // -- Cloud API keys (compile-time via --dart-define-from-file=.env) --
  static const String geminiApiKey =
      String.fromEnvironment('GEMINI_API_KEY');
  static const String groqApiKey =
      String.fromEnvironment('GROQ_API_KEY');
  static const String openRouterApiKey =
      String.fromEnvironment('OPENROUTER_API_KEY');

  /// Whether any cloud LLM API key is configured.
  static bool get hasCloudKeys =>
      geminiApiKey.isNotEmpty ||
      groqApiKey.isNotEmpty ||
      openRouterApiKey.isNotEmpty;

  // -- Download --
  static const int downloadRetries = 3;
  static const double storageBufferMultiplier = 1.1; // need 10% extra space
  static const Duration downloadConnectTimeout = Duration(seconds: 30);
  static const Duration downloadReceiveTimeout = Duration(seconds: 30);
  static const Duration retryBaseDelay = Duration(seconds: 2);
  static const int hashChunkSizeBytes = 1024 * 1024; // 1MB for SHA-256
  static const String modelSubdirectory = 'models';
  static const String partFileExtension = '.part';

  // -- SLM defaults (cloud / thinking-mode) --
  static const double slmDefaultTemperature = 0.7;
  static const int slmDefaultMaxTokens = 80;
  static const double slmDefaultTopP = 0.95;

  // -- SLM defaults for local on-device model (Qwen3-0.6B non-thinking) --
  // Qwen3-0.6B-GGUF model card recommends top_p=0.8 for non-thinking mode.
  // Repeat penalty 1.3 reduces the echoing behaviour common in quantized small
  // models. (llamadart maps GenerationParams.penalty → llama_sampler_init_penalties
  // penalty_repeat; presence_penalty is not yet exposed by llamadart 0.6.10.)
  static const double slmLocalTopP = 0.8;
  static const double slmLocalRepeatPenalty = 1.3;
  static const int slmLocalMaxTokens = 120;

  /// Returns tier-specific SLM configuration.
  static SlmTierConfig slmConfigForTier(DeviceTier tier) => switch (tier) {
        DeviceTier.tier2Optimal => const SlmTierConfig(
            contextSize: 8192,
            gpuLayers: 0,
            batchSize: 512,
          ),
        DeviceTier.tier1Standard => const SlmTierConfig(
            // 2048 tokens is enough for a chat turn and halves KV-cache RAM,
            // which meaningfully reduces SLM cold-start load time on 6 GB devices.
            contextSize: 2048,
            gpuLayers: 0,
            batchSize: 512,
          ),
        DeviceTier.tier3Basic => const SlmTierConfig(
            contextSize: 2048,
            gpuLayers: 0,
            batchSize: 256,
          ),
        DeviceTier.unsupported => const SlmTierConfig(
            contextSize: 2048,
            gpuLayers: 0,
            batchSize: 256,
          ),
      };
}

/// Per-tier SLM loading parameters.
class SlmTierConfig {
  const SlmTierConfig({
    required this.contextSize,
    required this.gpuLayers,
    required this.batchSize,
  });

  final int contextSize;
  final int gpuLayers;
  final int batchSize;
}
