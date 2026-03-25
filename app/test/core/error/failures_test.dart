import 'package:flutter_test/flutter_test.dart';
import 'package:seedsower_ai/core/error/failures.dart';

void main() {
  group('Failure sealed class', () {
    test('UnsupportedDevice has correct message and RAM info', () {
      const failure = UnsupportedDevice(totalRamBytes: 2147483648);
      expect(failure.message, 'Device RAM too low');
      expect(failure.totalRamBytes, 2147483648);
      expect(failure.details, isNull);
    });

    test('InsufficientRam carries required and available bytes', () {
      const failure = InsufficientRam(
        requiredBytes: 4000000000,
        availableBytes: 2000000000,
      );
      expect(failure.message, 'Insufficient RAM');
      expect(failure.requiredBytes, 4000000000);
      expect(failure.availableBytes, 2000000000);
    });

    test('ModelCorrupted carries model name and both hashes', () {
      const failure = ModelCorrupted(
        modelName: 'qwen3-4b',
        expectedHash: 'abc123',
        actualHash: 'def456',
      );
      expect(failure.message, 'Model file corrupted');
      expect(failure.modelName, 'qwen3-4b');
      expect(failure.expectedHash, 'abc123');
      expect(failure.actualHash, 'def456');
    });

    test('pattern matching covers all Failure subtypes', () {
      final failures = <Failure>[
        const UnsupportedDevice(totalRamBytes: 0),
        const InsufficientRam(requiredBytes: 1, availableBytes: 0),
        const ModelNotFound(modelName: 'test'),
        const ModelCorrupted(
          modelName: 'test',
          expectedHash: 'a',
          actualHash: 'b',
        ),
        const ModelLoadFailed(modelName: 'test', error: 'err'),
        const NoConnection(),
        const NetworkTimeout(),
        const DownloadFailed(url: 'http://test', statusCode: 404),
        const InsufficientStorage(requiredBytes: 1, availableBytes: 0),
        const StorageReadFailed(path: '/test'),
        const StorageWriteFailed(path: '/test'),
        const SttFailed(error: 'err'),
        const SlmFailed(error: 'err'),
        const TtsFailed(error: 'err'),
        const PipelineTimeout(phase: 'stt', duration: Duration(seconds: 30)),
      ];

      for (final failure in failures) {
        // Exhaustive switch — compiler ensures all cases covered.
        final result = switch (failure) {
          DeviceFailure() => 'device',
          ModelFailure() => 'model',
          NetworkFailure() => 'network',
          StorageFailure() => 'storage',
          PipelineFailure() => 'pipeline',
          MissionFailure() => 'mission',
        };
        expect(result, isNotEmpty);
      }
    });
  });
}
