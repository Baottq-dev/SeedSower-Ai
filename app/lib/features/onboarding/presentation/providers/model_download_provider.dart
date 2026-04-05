import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seedsower_ai/core/constants/app_constants.dart';
import 'package:seedsower_ai/core/constants/model_manifest.dart';
import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/core/error/result.dart';
import 'package:seedsower_ai/core/utils/device_info_provider.dart';
import 'package:seedsower_ai/features/onboarding/data/download_persistence.dart';
import 'package:seedsower_ai/features/onboarding/data/model_download_service.dart';
import 'package:seedsower_ai/features/onboarding/data/model_download_state.dart';
import 'package:seedsower_ai/features/onboarding/data/services/connectivity_service.dart';
import 'package:seedsower_ai/features/onboarding/data/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ---------------------------------------------------------------------------
// Dependency providers
// ---------------------------------------------------------------------------

final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) {
  return SharedPreferences.getInstance();
});

final downloadPersistenceProvider = FutureProvider<DownloadPersistence>((ref) async {
  final prefs = await ref.watch(sharedPreferencesProvider.future);
  return DownloadPersistence(prefs: prefs);
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return ConnectivityService();
});

final dioProvider = Provider<Dio>((ref) {
  return Dio(BaseOptions(
    connectTimeout: AppConstants.downloadConnectTimeout,
    receiveTimeout: AppConstants.downloadReceiveTimeout,
  ));
});

// ---------------------------------------------------------------------------
// Download notifier
// ---------------------------------------------------------------------------

/// Manages the overall model download lifecycle.
///
/// Coordinates storage checks, connectivity, wakelock, and delegates to
/// [ModelDownloadService] for the actual download + verify work.
class ModelDownloadNotifier extends AsyncNotifier<OverallDownloadState> {
  late ModelDownloadService _service;
  StreamSubscription<DownloadEvent>? _subscription;

  /// Returns the list of models to download (always uses cloud fallback SLM).
  List<ModelInfo> _modelsToDownload(TierManifest manifest) {
    return manifest.modelsForDownload();
  }

  @override
  Future<OverallDownloadState> build() async {
    final persistence = await ref.watch(downloadPersistenceProvider.future);
    final manifest = await ref.watch(tierManifestProvider.future);
    final dio = ref.watch(dioProvider);
    final storage = ref.watch(storageServiceProvider);
    final connectivity = ref.watch(connectivityServiceProvider);

    _service = ModelDownloadService(
      dio: dio,
      persistence: persistence,
      storageService: storage,
      connectivityService: connectivity,
    );

    ref.onDispose(() {
      _subscription?.cancel();
      _service.cancel();
    });

    // Restore persisted state
    return _restoreState(manifest, persistence);
  }

  /// Restore download state from persistence + disk.
  Future<OverallDownloadState> _restoreState(
    TierManifest manifest,
    DownloadPersistence persistence,
  ) async {
    if (persistence.wasDownloadSkipped()) {
      return const OverallDownloadState(
        ttsViStatus: ModelNotStarted(),
        ttsStatus: ModelNotStarted(),
        sttStatus: ModelNotStarted(),
        slmStatus: ModelNotStarted(),
        phase: DownloadPhase.skipped,
      );
    }

    // Check each model's status on disk
    var current = const OverallDownloadState.initial();
    for (final model in _modelsToDownload(manifest)) {
      final status = await _service.getModelStatus(model);
      current = current.withStatus(model.type, status);
    }

    final phase =
        current.isComplete ? DownloadPhase.complete : DownloadPhase.notStarted;
    return current.copyWith(phase: phase);
  }

  /// Start downloading all models.
  Future<void> startDownload() async {
    await _subscription?.cancel();
    _subscription = null;
    final manifest = await ref.read(tierManifestProvider.future);
    final storage = ref.read(storageServiceProvider);
    final connectivity = ref.read(connectivityServiceProvider);

    // 1. Check connectivity
    state = AsyncData(
      state.requireValue
          .copyWith(phase: DownloadPhase.checkingConnectivity, clearError: true),
    );
    final connected = await connectivity.hasConnection();
    if (!connected) {
      state = AsyncData(
        state.requireValue.copyWith(
          phase: DownloadPhase.error,
          errorFailure: const NoConnection(),
        ),
      );
      return;
    }

    // 2. Check storage
    state = AsyncData(
      state.requireValue.copyWith(phase: DownloadPhase.checkingStorage),
    );
    final storageResult =
        await storage.checkSufficientStorage(_modelsToDownload(manifest));
    if (storageResult case Err(:final failure)) {
      state = AsyncData(
        state.requireValue.copyWith(
          phase: DownloadPhase.error,
          errorFailure: failure,
        ),
      );
      return;
    }

    // 3. Enable wakelock
    await connectivity.enableWakelock();

    // 4. Start downloading
    state = AsyncData(
      state.requireValue.copyWith(phase: DownloadPhase.downloading),
    );

    final stream = _service.downloadAll(_modelsToDownload(manifest));
    _subscription = stream.listen(
      _onDownloadEvent,
      onError: (Object error) {
        state = AsyncData(
          state.requireValue.copyWith(phase: DownloadPhase.error),
        );
      },
      onDone: () async {
        await connectivity.disableWakelock();
      },
    );
  }

  /// Cancel the current download.
  Future<void> cancel() async {
    await _subscription?.cancel();
    _subscription = null;
    await _service.cancel();
    final connectivity = ref.read(connectivityServiceProvider);
    await connectivity.disableWakelock();
    state = AsyncData(
      state.requireValue.copyWith(phase: DownloadPhase.paused),
    );
  }

  /// Skip model downloads (text-only mode).
  Future<void> skip() async {
    await _subscription?.cancel();
    _subscription = null;
    await _service.cancel();
    final persistence = await ref.read(downloadPersistenceProvider.future);
    await persistence.setDownloadSkipped(skipped: true);
    final connectivity = ref.read(connectivityServiceProvider);
    await connectivity.disableWakelock();
    state = AsyncData(
      state.requireValue.copyWith(phase: DownloadPhase.skipped),
    );
  }

  /// Retry downloading after an error.
  Future<void> retry() async {
    await startDownload();
  }

  // ---------------------------------------------------------------------------
  // Event handling
  // ---------------------------------------------------------------------------

  void _onDownloadEvent(DownloadEvent event) {
    final current = state.requireValue;

    switch (event) {
      case DownloadProgress(:final modelType, :final bytesDownloaded,
            :final totalBytes, :final bytesPerSecond):
        state = AsyncData(current.withStatus(
          modelType,
          ModelDownloading(
            bytesDownloaded: bytesDownloaded,
            totalBytes: totalBytes,
            bytesPerSecond: bytesPerSecond,
          ),
        ));

      case DownloadModelComplete(:final modelType):
        state = AsyncData(
          current.withStatus(modelType, const ModelComplete()),
        );

      case DownloadHashFailed(
            :final modelType,
            :final expectedHash,
            :final actualHash):
        state = AsyncData(current
            .withStatus(
              modelType,
              ModelFailed(
                failure: ModelCorrupted(
                  modelName: modelType.name,
                  expectedHash: expectedHash,
                  actualHash: actualHash,
                ),
                retriesLeft: 0,
              ),
            )
            .copyWith(phase: DownloadPhase.error));

      case DownloadAllComplete():
        state = AsyncData(
          current.copyWith(phase: DownloadPhase.complete),
        );

      case DownloadError(:final modelType, :final failure):
        state = AsyncData(current
            .withStatus(
              modelType,
              ModelFailed(failure: failure, retriesLeft: 0),
            )
            .copyWith(phase: DownloadPhase.error));
    }
  }
}

// ---------------------------------------------------------------------------
// Public providers
// ---------------------------------------------------------------------------

/// Main download state provider.
final modelDownloadProvider =
    AsyncNotifierProvider<ModelDownloadNotifier, OverallDownloadState>(
  ModelDownloadNotifier.new,
);

/// Whether all models are ready (downloaded + verified).
final allModelsReadyProvider = FutureProvider<bool>((ref) async {
  final downloadState = await ref.watch(modelDownloadProvider.future);
  return downloadState.isComplete;
});

/// Whether the user chose to skip downloads.
final downloadSkippedProvider = FutureProvider<bool>((ref) async {
  final persistence = await ref.watch(downloadPersistenceProvider.future);
  return persistence.wasDownloadSkipped();
});
