import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:seedsower_ai/core/constants/app_constants.dart';
import 'package:seedsower_ai/core/constants/model_manifest.dart';
import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/core/error/result.dart';

/// Handles storage checks, file operations, and SHA-256 verification
/// for downloaded AI model files.
class StorageService {
  StorageService({MethodChannel? channel})
      : _channel =
            channel ?? const MethodChannel('com.seedsower.seedsower_ai/device_info');

  final MethodChannel _channel;

  /// Returns available storage bytes at the app's data directory.
  ///
  /// Uses Android StatFs via platform channel.
  /// Returns 0 on failure (non-Android platforms or channel error).
  Future<int> getAvailableStorageBytes() async {
    try {
      final result = await _channel.invokeMethod<int>('getAvailableStorage');
      return result ?? 0;
    } on PlatformException {
      return 0;
    }
  }

  /// Checks if the device has enough storage for a list of [models].
  ///
  /// Applies [AppConstants.storageBufferMultiplier] (1.1x) safety buffer.
  /// Returns [Err] with [InsufficientStorage] if not enough space.
  ///
  /// Use [TierManifest.modelsForDownload] to get the correct model list
  /// (which accounts for cloud fallback SLM when API keys are configured).
  Future<Result<void>> checkSufficientStorage(List<ModelInfo> models) async {
    final available = await getAvailableStorageBytes();
    final totalBytes = models.fold<int>(0, (sum, m) => sum + m.downloadSizeBytes);
    final required =
        (totalBytes * AppConstants.storageBufferMultiplier).ceil();

    if (available < required) {
      return Err(InsufficientStorage(
        requiredBytes: required,
        availableBytes: available,
      ));
    }
    return const Success(null);
  }

  /// Computes SHA-256 hash of a file, reading in chunks on a separate isolate.
  ///
  /// Returns lowercase hex string. Runs on isolate to avoid blocking UI
  /// (important for 2.5GB SLM file which takes ~15-30s on mid-range phone).
  Future<String> computeFileSha256(String filePath) async {
    return Isolate.run(() => _computeSha256(filePath));
  }

  /// Returns the base model directory path.
  Future<String> getModelBaseDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    return '${appDir.path}/${AppConstants.modelSubdirectory}';
  }

  /// Returns the model directory path for a given [type].
  /// e.g. `{appDocDir}/models/stt/`
  Future<String> getModelDirectory(AiModelType type) async {
    final base = await getModelBaseDirectory();
    final subdir = switch (type) {
      AiModelType.stt => 'stt',
      AiModelType.slm => 'slm',
      AiModelType.tts => 'tts',
      AiModelType.ttsVi => 'tts_vi',
    };
    return '$base/$subdir';
  }

  /// Ensures all model subdirectories exist on disk.
  Future<void> ensureModelDirectories() async {
    for (final type in AiModelType.values) {
      final dir = await getModelDirectory(type);
      await Directory(dir).create(recursive: true);
    }
  }

  /// Returns the full file path for a model file on disk.
  Future<String> getModelFilePath(AiModelType type, String fileName) async {
    final dir = await getModelDirectory(type);
    return '$dir/$fileName';
  }

  /// Checks if a file exists on disk with the expected size.
  Future<bool> isFileComplete(String filePath, int expectedSizeBytes) async {
    final file = File(filePath);
    if (!file.existsSync()) return false;
    final stat = await file.stat();
    return stat.size == expectedSizeBytes;
  }

  /// Returns the size of a file in bytes, or 0 if it doesn't exist.
  Future<int> getFileSize(String filePath) async {
    final file = File(filePath);
    if (!file.existsSync()) return 0;
    final stat = await file.stat();
    return stat.size;
  }

  /// Deletes a file at [filePath]. No-op if it doesn't exist.
  Future<void> deleteFile(String filePath) async {
    final file = File(filePath);
    if (file.existsSync()) {
      await file.delete();
    }
  }

  /// Deletes a directory at [dirPath] recursively. No-op if it doesn't exist.
  Future<void> deleteDirectory(String dirPath) async {
    final dir = Directory(dirPath);
    if (dir.existsSync()) {
      await dir.delete(recursive: true);
    }
  }
}

/// Pure function for SHA-256 computation — runs on isolate.
/// Reads the file in 1MB chunks to avoid loading it all into memory.
String _computeSha256(String filePath) {
  final file = File(filePath);
  final digestSink = _DigestSink();
  final sink = sha256.startChunkedConversion(digestSink);

  final raf = file.openSync();
  try {
    final buffer = Uint8List(AppConstants.hashChunkSizeBytes);
    int bytesRead;
    do {
      bytesRead = raf.readIntoSync(buffer);
      if (bytesRead > 0) {
        sink.add(bytesRead == buffer.length
            ? buffer
            : Uint8List.view(buffer.buffer, 0, bytesRead));
      }
    } while (bytesRead > 0);
    sink.close();
    return digestSink.result.toString();
  } finally {
    raf.closeSync();
  }
}

/// Simple sink that captures the final Digest value.
class _DigestSink implements Sink<Digest> {
  late Digest result;

  @override
  void add(Digest data) {
    result = data;
  }

  @override
  void close() {}
}
