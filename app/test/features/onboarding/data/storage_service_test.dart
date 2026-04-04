import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seedsower_ai/core/constants/app_constants.dart';
import 'package:seedsower_ai/core/constants/model_manifest.dart';
import 'package:seedsower_ai/core/utils/device_info.dart';
import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/core/error/result.dart';
import 'package:seedsower_ai/features/onboarding/data/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late StorageService storageService;
  late MethodChannel channel;

  setUp(() {
    channel = const MethodChannel('com.seedsower.seedsower_ai/device_info');
    storageService = StorageService(channel: channel);
  });

  group('StorageService', () {
    group('getAvailableStorageBytes', () {
      test('returns value from platform channel', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getAvailableStorage') return 10 * 1024 * 1024 * 1024; // 10GB
          return null;
        });

        final bytes = await storageService.getAvailableStorageBytes();
        expect(bytes, 10 * 1024 * 1024 * 1024);
      });

      test('returns 0 on platform exception', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
          throw PlatformException(code: 'ERROR');
        });

        final bytes = await storageService.getAvailableStorageBytes();
        expect(bytes, 0);
      });
    });

    group('checkSufficientStorage', () {
      test('returns Success when storage is sufficient', () async {
        // Tier 2 + cloud fallback SLM: total ~1.23GB, with 1.1x buffer = ~1.35GB
        // Available: 3GB — plenty of space
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getAvailableStorage') {
            return 3 * 1024 * 1024 * 1024; // 3GB
          }
          return null;
        });

        final manifest = getManifestForTier(DeviceTier.tier2Optimal);
        final result =
            await storageService.checkSufficientStorage(manifest.modelsForDownload());
        expect(result.isSuccess, true);
      });

      test('returns Err(InsufficientStorage) when not enough space', () async {
        // Tier 2 + cloud fallback SLM: total ~1.23GB, with 1.1x = ~1.35GB
        // Available: 500MB — too little
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getAvailableStorage') {
            return 500 * 1024 * 1024; // 500MB
          }
          return null;
        });

        final manifest = getManifestForTier(DeviceTier.tier2Optimal);
        final models = manifest.modelsForDownload();
        final result =
            await storageService.checkSufficientStorage(models);

        expect(result.isError, true);
        final err = result as Err<void>;
        expect(err.failure, isA<InsufficientStorage>());

        final failure = err.failure as InsufficientStorage;
        expect(failure.availableBytes, 500 * 1024 * 1024);
        final totalBytes =
            models.fold<int>(0, (sum, m) => sum + m.downloadSizeBytes);
        expect(
          failure.requiredBytes,
          (totalBytes * AppConstants.storageBufferMultiplier).ceil(),
        );
      });
    });

    group('computeFileSha256', () {
      test('computes correct hash for known content', () async {
        // Create a temp file with known content
        final tempDir = Directory.systemTemp.createTempSync('sha256_test_');
        final tempFile = File('${tempDir.path}/test.bin');
        try {
          // Write known content: "Hello, SeedSower AI!"
          const content = 'Hello, SeedSower AI!';
          tempFile.writeAsStringSync(content);

          // Compute expected hash
          final expectedHash =
              sha256.convert(content.codeUnits).toString();

          // Compute with our service (runs on isolate)
          final actualHash =
              await storageService.computeFileSha256(tempFile.path);

          expect(actualHash, expectedHash);
        } finally {
          tempDir.deleteSync(recursive: true);
        }
      });

      test('computes correct hash for multi-chunk file', () async {
        // Create a file larger than 1 chunk (1MB)
        final tempDir = Directory.systemTemp.createTempSync('sha256_chunk_');
        final tempFile = File('${tempDir.path}/large.bin');
        try {
          // Write 2MB of zeros
          final chunk = List.filled(1024 * 1024, 0);
          final sink = tempFile.openWrite();
          sink.add(chunk);
          sink.add(chunk);
          await sink.close();

          // Compute expected hash
          final allBytes = <int>[];
          allBytes.addAll(chunk);
          allBytes.addAll(chunk);
          final expectedHash = sha256.convert(allBytes).toString();

          final actualHash =
              await storageService.computeFileSha256(tempFile.path);

          expect(actualHash, expectedHash);
        } finally {
          tempDir.deleteSync(recursive: true);
        }
      });
    });

    group('file operations', () {
      test('isFileComplete returns false for non-existent file', () async {
        final result =
            await storageService.isFileComplete('/non/existent/path', 100);
        expect(result, false);
      });

      test('isFileComplete returns true when size matches', () async {
        final tempDir = Directory.systemTemp.createTempSync('file_check_');
        final tempFile = File('${tempDir.path}/model.onnx');
        try {
          tempFile.writeAsBytesSync(List.filled(256, 0));
          final result =
              await storageService.isFileComplete(tempFile.path, 256);
          expect(result, true);
        } finally {
          tempDir.deleteSync(recursive: true);
        }
      });

      test('isFileComplete returns false when size mismatches', () async {
        final tempDir = Directory.systemTemp.createTempSync('file_mismatch_');
        final tempFile = File('${tempDir.path}/model.onnx');
        try {
          tempFile.writeAsBytesSync(List.filled(256, 0));
          final result =
              await storageService.isFileComplete(tempFile.path, 512);
          expect(result, false);
        } finally {
          tempDir.deleteSync(recursive: true);
        }
      });

      test('getFileSize returns 0 for non-existent file', () async {
        final size = await storageService.getFileSize('/non/existent/path');
        expect(size, 0);
      });

      test('deleteFile removes existing file', () async {
        final tempDir = Directory.systemTemp.createTempSync('delete_test_');
        final tempFile = File('${tempDir.path}/temp.bin');
        try {
          tempFile.writeAsBytesSync([1, 2, 3]);
          expect(tempFile.existsSync(), true);

          await storageService.deleteFile(tempFile.path);
          expect(tempFile.existsSync(), false);
        } finally {
          if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
        }
      });

      test('deleteFile is no-op for non-existent file', () async {
        // Should not throw
        await storageService.deleteFile('/non/existent/file.bin');
      });
    });
  });
}
