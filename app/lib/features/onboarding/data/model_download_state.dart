import 'package:seedsower_ai/core/constants/model_manifest.dart';
import 'package:seedsower_ai/core/error/failures.dart';

/// Phase of the overall download process.
enum DownloadPhase {
  notStarted,
  checkingStorage,
  checkingConnectivity,
  downloading,
  paused,
  complete,
  skipped,
  error,
}

// ---------------------------------------------------------------------------
// Per-model download status
// ---------------------------------------------------------------------------

/// Status of a single model's download.
sealed class ModelDownloadStatus {
  const ModelDownloadStatus();
}

/// Model has not been downloaded yet.
final class ModelNotStarted extends ModelDownloadStatus {
  const ModelNotStarted();
}

/// Model is currently being downloaded.
final class ModelDownloading extends ModelDownloadStatus {
  const ModelDownloading({
    required this.bytesDownloaded,
    required this.totalBytes,
    required this.bytesPerSecond,
  });

  final int bytesDownloaded;
  final int totalBytes;
  final int bytesPerSecond;

  /// Progress fraction 0.0 – 1.0.
  double get progress => totalBytes > 0 ? bytesDownloaded / totalBytes : 0.0;

  /// Human-readable download speed, e.g. "1.2 MB/s".
  String get speedFormatted {
    final mbps = bytesPerSecond / (1024 * 1024);
    if (mbps >= 1) return '${mbps.toStringAsFixed(1)} MB/s';
    final kbps = bytesPerSecond / 1024;
    return '${kbps.toStringAsFixed(0)} KB/s';
  }

  /// Estimated time remaining as a human-readable string.
  String get etaFormatted {
    if (bytesPerSecond <= 0) return '--';
    final remainingBytes = totalBytes - bytesDownloaded;
    final remainingSeconds = remainingBytes ~/ bytesPerSecond;
    if (remainingSeconds >= 60) {
      final minutes = remainingSeconds ~/ 60;
      final seconds = remainingSeconds % 60;
      return '~$minutes phut $seconds giay';
    }
    return '~$remainingSeconds giay';
  }
}

/// Model download complete, verifying SHA-256 hash.
final class ModelVerifying extends ModelDownloadStatus {
  const ModelVerifying();
}

/// Model has been extracted from archive (Kokoro tar.bz2).
final class ModelExtracting extends ModelDownloadStatus {
  const ModelExtracting();
}

/// Model is fully downloaded and verified.
final class ModelComplete extends ModelDownloadStatus {
  const ModelComplete();
}

/// Model download failed.
final class ModelFailed extends ModelDownloadStatus {
  const ModelFailed({required this.failure, required this.retriesLeft});

  final Failure failure;
  final int retriesLeft;
}

// ---------------------------------------------------------------------------
// Download events (emitted by ModelDownloadService stream)
// ---------------------------------------------------------------------------

/// Events emitted by the download service during operation.
sealed class DownloadEvent {
  const DownloadEvent();
}

/// Progress update for a single model file.
final class DownloadProgress extends DownloadEvent {
  const DownloadProgress({
    required this.modelType,
    required this.bytesDownloaded,
    required this.totalBytes,
    required this.bytesPerSecond,
  });

  final AiModelType modelType;
  final int bytesDownloaded;
  final int totalBytes;
  final int bytesPerSecond;
}

/// A single model finished downloading and passed SHA-256 verification.
final class DownloadModelComplete extends DownloadEvent {
  const DownloadModelComplete({required this.modelType});

  final AiModelType modelType;
}

/// SHA-256 hash verification failed for a model.
final class DownloadHashFailed extends DownloadEvent {
  const DownloadHashFailed({
    required this.modelType,
    required this.expectedHash,
    required this.actualHash,
  });

  final AiModelType modelType;
  final String expectedHash;
  final String actualHash;
}

/// All models finished downloading and verifying.
final class DownloadAllComplete extends DownloadEvent {
  const DownloadAllComplete();
}

/// Download error for a specific model.
final class DownloadError extends DownloadEvent {
  const DownloadError({required this.modelType, required this.failure});

  final AiModelType modelType;
  final Failure failure;
}

// ---------------------------------------------------------------------------
// Aggregate state (visible to UI via provider)
// ---------------------------------------------------------------------------

/// Overall download state for all four models.
class OverallDownloadState {
  const OverallDownloadState({
    required this.ttsViStatus,
    required this.ttsStatus,
    required this.sttStatus,
    required this.slmStatus,
    required this.phase,
    this.errorFailure,
  });

  /// Initial state: nothing started.
  const OverallDownloadState.initial()
      : ttsViStatus = const ModelNotStarted(),
        ttsStatus = const ModelNotStarted(),
        sttStatus = const ModelNotStarted(),
        slmStatus = const ModelNotStarted(),
        phase = DownloadPhase.notStarted,
        errorFailure = null;

  final ModelDownloadStatus ttsViStatus;
  final ModelDownloadStatus ttsStatus;
  final ModelDownloadStatus sttStatus;
  final ModelDownloadStatus slmStatus;
  final DownloadPhase phase;

  /// The specific failure that caused [DownloadPhase.error], if applicable.
  ///
  /// Allows the UI to show actionable messages (e.g. "No Wi-Fi" vs
  /// "Not enough storage") instead of a generic error.
  final Failure? errorFailure;

  /// True when all four models are downloaded and verified.
  bool get isComplete =>
      ttsViStatus is ModelComplete &&
      ttsStatus is ModelComplete &&
      sttStatus is ModelComplete &&
      slmStatus is ModelComplete;

  /// Create a copy with updated fields.
  ///
  /// Pass [clearError: true] to reset [errorFailure] to null.
  OverallDownloadState copyWith({
    ModelDownloadStatus? ttsViStatus,
    ModelDownloadStatus? ttsStatus,
    ModelDownloadStatus? sttStatus,
    ModelDownloadStatus? slmStatus,
    DownloadPhase? phase,
    Failure? errorFailure,
    bool clearError = false,
  }) {
    return OverallDownloadState(
      ttsViStatus: ttsViStatus ?? this.ttsViStatus,
      ttsStatus: ttsStatus ?? this.ttsStatus,
      sttStatus: sttStatus ?? this.sttStatus,
      slmStatus: slmStatus ?? this.slmStatus,
      phase: phase ?? this.phase,
      errorFailure:
          clearError ? null : (errorFailure ?? this.errorFailure),
    );
  }

  /// Get the status for a specific model type.
  ModelDownloadStatus statusFor(AiModelType type) => switch (type) {
        AiModelType.ttsVi => ttsViStatus,
        AiModelType.tts => ttsStatus,
        AiModelType.stt => sttStatus,
        AiModelType.slm => slmStatus,
      };

  /// Return a copy with the status for [type] updated.
  OverallDownloadState withStatus(
    AiModelType type,
    ModelDownloadStatus status,
  ) =>
      switch (type) {
        AiModelType.ttsVi => copyWith(ttsViStatus: status),
        AiModelType.tts => copyWith(ttsStatus: status),
        AiModelType.stt => copyWith(sttStatus: status),
        AiModelType.slm => copyWith(slmStatus: status),
      };
}
