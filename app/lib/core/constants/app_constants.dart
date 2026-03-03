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
  static const Duration modelLoadTimeout = Duration(seconds: 30);
  static const Duration sttTimeout = Duration(seconds: 10);
  static const Duration slmTimeout = Duration(seconds: 60);
  static const Duration ttsTimeout = Duration(seconds: 10);

  /// Delay between model unload and next load for GC.
  static const Duration gcDelayBetweenModels = Duration(milliseconds: 500);

  // -- Recording --
  static const int maxRecordingDurationSeconds = 30;

  // -- Conversation --
  static const int maxConversationTurns = 50;

  // -- Download --
  static const int downloadRetries = 3;
  static const double storageBufferMultiplier = 1.1; // need 10% extra space
  static const Duration downloadConnectTimeout = Duration(seconds: 30);
  static const Duration downloadReceiveTimeout = Duration(seconds: 30);
  static const Duration retryBaseDelay = Duration(seconds: 2);
  static const int hashChunkSizeBytes = 1024 * 1024; // 1MB for SHA-256
  static const String modelSubdirectory = 'models';
  static const String partFileExtension = '.part';
  static const String sideloadDirectory = 'SeedSowerAI/models';
}
