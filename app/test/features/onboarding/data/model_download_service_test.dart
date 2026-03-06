import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:seedsower_ai/core/constants/model_manifest.dart';
import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/features/onboarding/data/download_persistence.dart';
import 'package:seedsower_ai/features/onboarding/data/model_download_service.dart';
import 'package:seedsower_ai/features/onboarding/data/model_download_state.dart';
import 'package:seedsower_ai/features/onboarding/data/services/connectivity_service.dart';
import 'package:seedsower_ai/features/onboarding/data/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

// -- Mocks --

class MockDio extends Mock implements Dio {}

class MockStorageService extends Mock implements StorageService {}

class MockConnectivityService extends Mock implements ConnectivityService {}

// -- Test manifest (small, fast) --

const _testFile = ModelFileEntry(
  fileName: 'test-model.bin',
  downloadUrl: 'https://example.com/test-model.bin',
  fileSizeBytes: 1024, // 1KB for testing
  sha256Hash: '', // skip hash check
);

const _testModel = ModelInfo(
  name: 'Test Model',
  type: AiModelType.slm,
  files: [_testFile],
  requiredRamBytes: 100,
  description: 'Test',
);

/// Creates a mock stream response body.
ResponseBody _mockResponseBody(int totalBytes) {
  // Emit data in 256-byte chunks
  final chunks = <Uint8List>[];
  int remaining = totalBytes;
  while (remaining > 0) {
    final size = remaining > 256 ? 256 : remaining;
    chunks.add(Uint8List(size));
    remaining -= size;
  }
  return ResponseBody(
    Stream.fromIterable(chunks),
    totalBytes,
  );
}

void main() {
  late MockDio mockDio;
  late DownloadPersistence persistence;
  late MockStorageService mockStorage;
  late MockConnectivityService mockConnectivity;
  late ModelDownloadService service;
  late Directory tempDir;

  setUpAll(() {
    registerFallbackValue(Options());
    registerFallbackValue(CancelToken());
    registerFallbackValue(AiModelType.stt);
  });

  setUp(() async {
    mockDio = MockDio();
    mockStorage = MockStorageService();
    mockConnectivity = MockConnectivityService();

    tempDir = Directory.systemTemp.createTempSync('download_test_');

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    persistence = DownloadPersistence(prefs: prefs);

    // Default stubs — paths point to real temp directory
    when(() => mockStorage.getModelFilePath(any(), any()))
        .thenAnswer((_) async => '${tempDir.path}/test-model.bin');
    when(() => mockStorage.isFileComplete(any(), any()))
        .thenAnswer((_) async => false);
    when(() => mockStorage.getFileSize(any())).thenAnswer((_) async => 0);
    when(() => mockStorage.ensureModelDirectories())
        .thenAnswer((_) async {});
    when(() => mockStorage.deleteFile(any())).thenAnswer((_) async {});
    when(() => mockStorage.getModelDirectory(any()))
        .thenAnswer((_) async => tempDir.path);
    when(() => mockConnectivity.hasConnection())
        .thenAnswer((_) async => true);

    service = ModelDownloadService(
      dio: mockDio,
      persistence: persistence,
      storageService: mockStorage,
      connectivityService: mockConnectivity,
      maxRetries: 1,
      retryBaseDelay: Duration.zero,
    );
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('ModelDownloadService', () {
    group('areAllModelsReady', () {
      test('returns false when no models are downloaded', () async {
        final models = [_testModel];
        expect(await service.areAllModelsReady(models), false);
      });

      test('returns true when all models are marked complete', () async {
        await persistence.setComplete('test-model.bin', complete: true);
        final models = [_testModel];
        expect(await service.areAllModelsReady(models), true);
      });
    });

    group('getModelStatus', () {
      test('returns ModelNotStarted for new model', () async {
        final status = await service.getModelStatus(_testModel);
        expect(status, isA<ModelNotStarted>());
      });

      test('returns ModelComplete for completed model', () async {
        await persistence.setComplete('test-model.bin', complete: true);
        final status = await service.getModelStatus(_testModel);
        expect(status, isA<ModelComplete>());
      });
    });

    group('downloadAll', () {
      test('skips already complete models', () async {
        await persistence.setComplete('test-model.bin', complete: true);
        final models = [_testModel];

        final events = await service.downloadAll(models).toList();

        expect(events, hasLength(2));
        expect(events[0], isA<DownloadModelComplete>());
        expect(events[1], isA<DownloadAllComplete>());

        // No HTTP requests should be made
        verifyNever(() => mockDio.get<ResponseBody>(
              any(),
              options: any(named: 'options'),
              cancelToken: any(named: 'cancelToken'),
            ));
      });

      test('emits progress events during download', () async {
        when(() => mockDio.get<ResponseBody>(
              any(),
              options: any(named: 'options'),
              cancelToken: any(named: 'cancelToken'),
            )).thenAnswer((_) async => Response(
              requestOptions: RequestOptions(),
              statusCode: 200,
              data: _mockResponseBody(1024),
            ));

        final models = [_testModel];
        final events = await service.downloadAll(models).toList();

        // Should have progress events + model complete + all complete
        final progressEvents =
            events.whereType<DownloadProgress>().toList();
        expect(progressEvents, isNotEmpty);

        final completeEvents =
            events.whereType<DownloadModelComplete>().toList();
        expect(completeEvents, hasLength(1));
        expect(completeEvents.first.modelType, AiModelType.slm);

        expect(events.last, isA<DownloadAllComplete>());
      });

      test('emits DownloadError on network failure after retries', () async {
        when(() => mockDio.get<ResponseBody>(
              any(),
              options: any(named: 'options'),
              cancelToken: any(named: 'cancelToken'),
            )).thenThrow(DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.connectionError,
        ));

        final models = [_testModel];
        final events = await service.downloadAll(models).toList();

        // Should end with an error event (after retries exhausted)
        final errorEvents = events.whereType<DownloadError>().toList();
        expect(errorEvents, isNotEmpty);
      });

      test('emits NoConnection when connectivity check fails', () async {
        when(() => mockDio.get<ResponseBody>(
              any(),
              options: any(named: 'options'),
              cancelToken: any(named: 'cancelToken'),
            )).thenThrow(DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.connectionError,
        ));
        when(() => mockConnectivity.hasConnection())
            .thenAnswer((_) async => false);

        final models = [_testModel];
        final events = await service.downloadAll(models).toList();

        final errorEvents = events.whereType<DownloadError>().toList();
        expect(errorEvents, isNotEmpty);
        expect(errorEvents.first.failure, isA<NoConnection>());
      });
    });

    group('cancel', () {
      test('stops download when cancel is called', () async {
        // Use a slow stream that we can control
        final controller = StreamController<Uint8List>();

        when(() => mockDio.get<ResponseBody>(
              any(),
              options: any(named: 'options'),
              cancelToken: any(named: 'cancelToken'),
            )).thenAnswer((_) async => Response(
              requestOptions: RequestOptions(),
              statusCode: 200,
              data: ResponseBody(controller.stream, 1024),
            ));

        final models = [_testModel];
        final events = <DownloadEvent>[];

        // Start download and immediately cancel
        final subscription =
            service.downloadAll(models).listen(events.add);

        // Allow one chunk
        controller.add(Uint8List(256));
        await Future<void>.delayed(const Duration(milliseconds: 50));

        await service.cancel();
        controller.add(Uint8List(256)); // This should be ignored
        await controller.close();
        await subscription.asFuture<void>();

        // Should not have DownloadAllComplete
        expect(events.whereType<DownloadAllComplete>(), isEmpty);
      });
    });

    group('resume', () {
      test('sends Range header when partial download exists', () async {
        // Simulate 512 bytes already downloaded
        await persistence.setBytesDownloaded('test-model.bin', 512);

        // Create a real .part file with 512 bytes
        final partPath = '${tempDir.path}/test-model.bin.part';
        File(partPath).writeAsBytesSync(Uint8List(512));

        when(() => mockStorage.getFileSize(any()))
            .thenAnswer((_) async => 512);

        when(() => mockDio.get<ResponseBody>(
              any(),
              options: any(named: 'options'),
              cancelToken: any(named: 'cancelToken'),
            )).thenAnswer((invocation) async {
          final options =
              invocation.namedArguments[#options] as Options?;
          // Verify Range header is present
          expect(options?.headers, isNotNull);
          expect(options!.headers!['Range'], 'bytes=512-');

          return Response(
            requestOptions: RequestOptions(),
            statusCode: 206,
            data: _mockResponseBody(512), // remaining 512 bytes
          );
        });

        final models = [_testModel];
        final events = await service.downloadAll(models).toList();

        final completeEvents =
            events.whereType<DownloadModelComplete>().toList();
        expect(completeEvents, hasLength(1));
      });
    });

    group('hash verification', () {
      test('emits DownloadHashFailed when hash mismatches', () async {
        const modelWithHash = ModelInfo(
          name: 'Hashed Model',
          type: AiModelType.stt,
          files: [
            ModelFileEntry(
              fileName: 'hashed-model.onnx',
              downloadUrl: 'https://example.com/hashed.onnx',
              fileSizeBytes: 1024,
              sha256Hash: 'expected_hash_abc123',
            ),
          ],
          requiredRamBytes: 100,
          description: 'Test',
        );

        when(() => mockStorage.getModelFilePath(AiModelType.stt, any()))
            .thenAnswer(
                (_) async => '${tempDir.path}/hashed-model.onnx');

        when(() => mockDio.get<ResponseBody>(
              any(),
              options: any(named: 'options'),
              cancelToken: any(named: 'cancelToken'),
            )).thenAnswer((_) async => Response(
              requestOptions: RequestOptions(),
              statusCode: 200,
              data: _mockResponseBody(1024),
            ));

        when(() => mockStorage.computeFileSha256(any()))
            .thenAnswer((_) async => 'wrong_hash_xyz789');

        final models = [modelWithHash];
        final events = await service.downloadAll(models).toList();

        final hashFailed =
            events.whereType<DownloadHashFailed>().toList();
        expect(hashFailed, hasLength(1));
        expect(hashFailed.first.expectedHash, 'expected_hash_abc123');
        expect(hashFailed.first.actualHash, 'wrong_hash_xyz789');

        // Should have deleted the corrupted file
        verify(() => mockStorage.deleteFile(any())).called(1);
      });
    });
  });
}
