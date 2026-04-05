import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import 'package:seedsower_ai/core/constants/app_constants.dart';
import 'package:seedsower_ai/core/constants/model_manifest.dart';
import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/features/onboarding/data/download_persistence.dart';
import 'package:seedsower_ai/features/onboarding/data/model_download_state.dart';
import 'package:seedsower_ai/features/onboarding/data/services/connectivity_service.dart';
import 'package:seedsower_ai/features/onboarding/data/services/storage_service.dart';

/// Core download engine for AI model files.
///
/// Handles downloading, resuming, verifying, and managing model files.
/// Business logic is decoupled from Riverpod — inject dependencies for testability.
class ModelDownloadService {
  ModelDownloadService({
    required Dio dio,
    required DownloadPersistence persistence,
    required StorageService storageService,
    required ConnectivityService connectivityService,
    int maxRetries = AppConstants.downloadRetries,
    Duration retryBaseDelay = AppConstants.retryBaseDelay,
  })  : _dio = dio,
        _persistence = persistence,
        _storageService = storageService,
        _connectivityService = connectivityService,
        _maxRetries = maxRetries,
        _retryBaseDelay = retryBaseDelay;

  final Dio _dio;
  final DownloadPersistence _persistence;
  final StorageService _storageService;
  final ConnectivityService _connectivityService;
  final int _maxRetries;
  final Duration _retryBaseDelay;

  CancelToken? _cancelToken;
  bool _cancelled = false;

  /// Download all models sequentially (expects order: TTS → STT → SLM).
  ///
  /// Emits [DownloadEvent]s for progress tracking.
  /// Skips models that are already complete on disk.
  Stream<DownloadEvent> downloadAll(List<ModelInfo> models) async* {
    _cancelled = false;
    _cancelToken = CancelToken();

    for (final model in models) {
      if (_cancelled) return;

      // Check if model already complete
      if (await _isModelComplete(model)) {
        yield DownloadModelComplete(modelType: model.type);
        continue;
      }

      // Download this model
      yield* _downloadModel(model);

      if (_cancelled) return;
    }

    if (!_cancelled) {
      yield const DownloadAllComplete();
    }
  }

  /// Cancel the current download.
  Future<void> cancel() async {
    _cancelled = true;
    _cancelToken?.cancel('User cancelled download');
  }

  /// Check if all models are already downloaded and verified.
  Future<bool> areAllModelsReady(List<ModelInfo> models) async {
    for (final model in models) {
      if (!await _isModelComplete(model)) return false;
    }
    return true;
  }

  /// Check the status of a single model on disk.
  Future<ModelDownloadStatus> getModelStatus(ModelInfo model) async {
    if (await _isModelComplete(model)) {
      return const ModelComplete();
    }

    // Check for partial download
    if (model.isArchive) {
      final archivePath = await _getArchivePath(model);
      final downloaded = await _storageService.getFileSize(archivePath);
      if (downloaded > 0) {
        return ModelDownloading(
          bytesDownloaded: downloaded,
          totalBytes: model.downloadSizeBytes,
          bytesPerSecond: 0,
        );
      }
    } else {
      // Sum up bytes across all files
      int totalDownloaded = 0;
      for (final file in model.files) {
        final path = await _storageService.getModelFilePath(
            model.type, file.fileName);
        final partPath = '$path${AppConstants.partFileExtension}';
        totalDownloaded += await _storageService.getFileSize(partPath);
        totalDownloaded += await _storageService.getFileSize(path);
      }
      if (totalDownloaded > 0) {
        return ModelDownloading(
          bytesDownloaded: totalDownloaded,
          totalBytes: model.downloadSizeBytes,
          bytesPerSecond: 0,
        );
      }
    }

    return const ModelNotStarted();
  }

  // ---------------------------------------------------------------------------
  // Private methods
  // ---------------------------------------------------------------------------

  /// Download a single model (archive or individual files).
  Stream<DownloadEvent> _downloadModel(ModelInfo model) async* {
    if (model.isArchive) {
      yield* _downloadArchiveModel(model);
    } else {
      yield* _downloadIndividualFiles(model);
    }
  }

  /// Download a model that is an archive (e.g. Kokoro tar.bz2).
  Stream<DownloadEvent> _downloadArchiveModel(ModelInfo model) async* {
    final archive = model.archive!;
    final archivePath = await _getArchivePath(model);
    final destDir = await _storageService.getModelDirectory(model.type);

    // 1. Download the archive file
    yield* _downloadSingleFile(
      url: archive.downloadUrl,
      destPath: archivePath,
      totalBytes: archive.fileSizeBytes,
      modelType: model.type,
      fileName: '${archive.extractedDirName}.tar.bz2',
    );

    if (_cancelled) return;

    // 2. Verify archive hash (skip if empty — hash not yet computed)
    if (archive.sha256Hash.isNotEmpty) {
      final hash = await _storageService.computeFileSha256(archivePath);
      if (hash != archive.sha256Hash) {
        await _storageService.deleteFile(archivePath);
        yield DownloadHashFailed(
          modelType: model.type,
          expectedHash: archive.sha256Hash,
          actualHash: hash,
        );
        return;
      }
    }

    // 3. Extract archive on isolate (avoids blocking the UI thread)
    yield DownloadProgress(
      modelType: model.type,
      bytesDownloaded: archive.fileSizeBytes,
      totalBytes: archive.fileSizeBytes,
      bytesPerSecond: 0,
    );

    await Isolate.run(() => _extractTarBz2(archivePath, destDir));

    // 4. Delete archive to free storage
    await _storageService.deleteFile(archivePath);

    await _markModelComplete(model);
    yield DownloadModelComplete(modelType: model.type);
  }

  /// Extract a tar.bz2 archive to [destDir]. Runs synchronously (call via Isolate.run).
  ///
  /// Guards against tar slip (path traversal): any entry whose resolved path
  /// falls outside [destDir] is silently skipped.
  static void _extractTarBz2(String archivePath, String destDir) {
    final normalizedDest = p.normalize(p.absolute(destDir));
    final bytes = File(archivePath).readAsBytesSync();
    final decompressed = BZip2Decoder().decodeBytes(bytes);
    final tar = TarDecoder().decodeBytes(decompressed);
    for (final file in tar) {
      final outPath = p.normalize(p.absolute(p.join(destDir, file.name)));
      // Reject path traversal entries (e.g. ../../etc/passwd)
      if (!outPath.startsWith('$normalizedDest${Platform.pathSeparator}') &&
          outPath != normalizedDest) {
        continue;
      }
      if (file.isFile) {
        File(outPath)
          ..createSync(recursive: true)
          ..writeAsBytesSync(file.content as List<int>);
      } else if (file.isSymbolicLink) {
        // Skip symlinks for security
      } else {
        Directory(outPath).createSync(recursive: true);
      }
    }
  }

  /// Download a model that consists of individual files.
  Stream<DownloadEvent> _downloadIndividualFiles(ModelInfo model) async* {
    int totalBytesDownloaded = 0;
    final totalBytes = model.downloadSizeBytes;

    for (final file in model.files) {
      if (_cancelled) return;

      final destPath =
          await _storageService.getModelFilePath(model.type, file.fileName);

      // Check if this file is already complete
      if (await _storageService.isFileComplete(destPath, file.fileSizeBytes)) {
        totalBytesDownloaded += file.fileSizeBytes;
        continue;
      }

      // Download this file
      await for (final event in _downloadSingleFile(
        url: file.downloadUrl,
        destPath: destPath,
        totalBytes: totalBytes,
        modelType: model.type,
        fileName: file.fileName,
        baseOffset: totalBytesDownloaded,
      )) {
        yield event;
      }

      if (_cancelled) return;

      // Verify hash if available
      if (file.sha256Hash.isNotEmpty) {
        final hash = await _storageService.computeFileSha256(destPath);
        if (hash != file.sha256Hash) {
          await _storageService.deleteFile(destPath);
          await _persistence.clear(file.fileName);
          yield DownloadHashFailed(
            modelType: model.type,
            expectedHash: file.sha256Hash,
            actualHash: hash,
          );
          return;
        }
      }

      totalBytesDownloaded += file.fileSizeBytes;
    }

    if (!_cancelled) {
      await _markModelComplete(model);
      yield DownloadModelComplete(modelType: model.type);
    }
  }

  /// Download a single file with resume support and retry logic.
  ///
  /// [baseOffset] is added to progress events so the UI shows total model progress.
  Stream<DownloadEvent> _downloadSingleFile({
    required String url,
    required String destPath,
    required int totalBytes,
    required AiModelType modelType,
    required String fileName,
    int baseOffset = 0,
  }) async* {
    final partPath = '$destPath${AppConstants.partFileExtension}';
    int retriesLeft = _maxRetries;

    while (retriesLeft >= 0) {
      try {
        // Check existing partial download
        int startByte = _persistence.getBytesDownloaded(fileName);
        final partFile = File(partPath);
        if (partFile.existsSync()) {
          final partSize = partFile.lengthSync();
          // Use the smaller of persisted and actual file size
          startByte = startByte.clamp(0, partSize);
          if (partSize != startByte) {
            // Persistence is stale, truncate or re-start
            startByte = partSize;
          }
        } else {
          startByte = 0;
        }

        // Build request options
        final options = Options(
          responseType: ResponseType.stream,
          headers: startByte > 0 ? {'Range': 'bytes=$startByte-'} : null,
        );

        final response = await _dio.get<ResponseBody>(
          url,
          options: options,
          cancelToken: _cancelToken,
        );

        final responseBody = response.data!;

        // Ensure parent directory exists before writing
        await partFile.parent.create(recursive: true);

        // Open file for append
        final sink = partFile.openWrite(
          mode: startByte > 0 ? FileMode.append : FileMode.write,
        );

        int bytesWritten = startByte;
        final speedTracker = _SpeedTracker();

        try {
          await for (final chunk in responseBody.stream) {
            if (_cancelled) {
              await _persistence.setBytesDownloaded(fileName, bytesWritten);
              return;
            }

            sink.add(chunk);
            bytesWritten += chunk.length;
            speedTracker.addBytes(chunk.length);

            // Persist progress periodically (every ~1MB)
            if (bytesWritten % (1024 * 1024) < chunk.length) {
              await _persistence.setBytesDownloaded(fileName, bytesWritten);
            }

            yield DownloadProgress(
              modelType: modelType,
              bytesDownloaded: baseOffset + bytesWritten,
              totalBytes: totalBytes,
              bytesPerSecond: speedTracker.bytesPerSecond,
            );
          }
        } finally {
          await sink.flush();
          await sink.close();
        }

        // Persist final byte count
        await _persistence.setBytesDownloaded(fileName, bytesWritten);

        // Rename .part to final path
        if (partFile.existsSync()) {
          await partFile.rename(destPath);
        }

        return; // Success — exit retry loop
      } on DioException catch (e) {
        if (_cancelled || e.type == DioExceptionType.cancel) return;

        retriesLeft--;
        if (retriesLeft < 0) {
          yield DownloadError(
            modelType: modelType,
            failure: _mapDioException(e),
          );
          return;
        }

        // Exponential backoff
        final delay = _retryBaseDelay *
            (1 << (_maxRetries - retriesLeft - 1));
        await Future<void>.delayed(delay);

        // Check connectivity before retrying
        final connected = await _connectivityService.hasConnection();
        if (!connected) {
          yield DownloadError(
            modelType: modelType,
            failure: const NoConnection(),
          );
          return;
        }
      }
    }
  }

  /// Check if all files for a model are present and complete.
  Future<bool> _isModelComplete(ModelInfo model) async {
 if (model.isArchive) {
 // Archive models are complete when the extracted directory exists.
 final archive = model.archive!;
 final dir = await _storageService.getModelDirectory(model.type);
 final extractedDir = Directory(p.join(dir, archive.extractedDirName));
 if (extractedDir.existsSync()) return true;
 // Fall back to persistence flag (handles freshly-extracted state).
 return _persistence.isComplete(archive.extractedDirName);
 }

 // Always check disk first — persistence may contain stale state from a
 // previous install or a model with an empty downloadUrl (e.g. cloud fallback
 // SLM that has no public URL yet). If the file exists with the correct
 // size, the model is complete regardless of the persistence flag.
 for (final file in model.files) {
 final path =
 await _storageService.getModelFilePath(model.type, file.fileName);
 if (await _storageService.isFileComplete(path, file.fileSizeBytes)) {
 // File on disk is valid — mark complete in persistence for next time.
 await _persistence.setComplete(file.fileName, complete: true);
 continue;
 }
 // File missing or wrong size — only acceptable if persistence already
 // confirmed it was downloaded (e.g. in-progress check during download).
 if (!_persistence.isComplete(file.fileName)) {
 return false;
 }
 }
 return true;
 } /// Mark all files in a model as complete in persistence.
  Future<void> _markModelComplete(ModelInfo model) async {
    if (model.isArchive) {
      await _persistence.setComplete(
        model.archive!.extractedDirName,
        complete: true,
      );
      return;
    }
    for (final file in model.files) {
      await _persistence.setComplete(file.fileName, complete: true);
    }
  }

  /// Get the path where the archive will be saved.
  Future<String> _getArchivePath(ModelInfo model) async {
    final dir = await _storageService.getModelDirectory(model.type);
    return '$dir/${model.archive!.extractedDirName}.tar.bz2';
  }

  Failure _mapDioException(DioException e) {
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout =>
        const NetworkTimeout(),
      DioExceptionType.connectionError => const NoConnection(),
      _ => DownloadFailed(
          url: e.requestOptions.uri.toString(),
          statusCode: e.response?.statusCode,
        ),
    };
  }
}

/// Tracks download speed as a rolling average over the last 5 seconds.
class _SpeedTracker {
  final _samples = <_SpeedSample>[];
  static const _windowMs = 5000;

  static const _maxSamples = 200;

  void addBytes(int bytes) {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_samples.length >= _maxSamples) _samples.removeAt(0);
    _samples.add(_SpeedSample(now, bytes));
    // Remove old samples outside the rolling window
    _samples.removeWhere((s) => now - s.timestamp > _windowMs);
  }

  int get bytesPerSecond {
    if (_samples.length < 2) return 0;
    final now = DateTime.now().millisecondsSinceEpoch;
    final cutoff = now - _windowMs;
    final recent = _samples.where((s) => s.timestamp >= cutoff);
    if (recent.isEmpty) return 0;

    final totalBytes = recent.fold<int>(0, (sum, s) => sum + s.bytes);
    final elapsed = now - recent.first.timestamp;
    if (elapsed <= 0) return 0;
    return (totalBytes * 1000 / elapsed).round();
  }
}

class _SpeedSample {
  const _SpeedSample(this.timestamp, this.bytes);
  final int timestamp;
  final int bytes;
}
