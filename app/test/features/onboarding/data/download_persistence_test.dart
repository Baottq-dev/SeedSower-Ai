import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:seedsower_ai/features/onboarding/data/download_persistence.dart';

void main() {
  late DownloadPersistence persistence;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    persistence = DownloadPersistence(prefs: prefs);
  });

  group('DownloadPersistence', () {
    group('bytesDownloaded', () {
      test('returns 0 when no data persisted', () {
        expect(persistence.getBytesDownloaded('model.gguf'), 0);
      });

      test('round-trip: set then get', () async {
        await persistence.setBytesDownloaded('model.gguf', 1024000);
        expect(persistence.getBytesDownloaded('model.gguf'), 1024000);
      });

      test('tracks different files independently', () async {
        await persistence.setBytesDownloaded('encoder.onnx', 100);
        await persistence.setBytesDownloaded('decoder.onnx', 200);

        expect(persistence.getBytesDownloaded('encoder.onnx'), 100);
        expect(persistence.getBytesDownloaded('decoder.onnx'), 200);
      });
    });

    group('isComplete', () {
      test('returns false when no data persisted', () {
        expect(persistence.isComplete('model.gguf'), false);
      });

      test('round-trip: set complete then check', () async {
        await persistence.setComplete('model.gguf', complete: true);
        expect(persistence.isComplete('model.gguf'), true);
      });

      test('can mark incomplete after being complete', () async {
        await persistence.setComplete('model.gguf', complete: true);
        await persistence.setComplete('model.gguf', complete: false);
        expect(persistence.isComplete('model.gguf'), false);
      });
    });

    group('clear', () {
      test('removes bytes and complete state for a single model', () async {
        await persistence.setBytesDownloaded('model.gguf', 5000);
        await persistence.setComplete('model.gguf', complete: true);

        await persistence.clear('model.gguf');

        expect(persistence.getBytesDownloaded('model.gguf'), 0);
        expect(persistence.isComplete('model.gguf'), false);
      });

      test('does not affect other models', () async {
        await persistence.setBytesDownloaded('encoder.onnx', 100);
        await persistence.setBytesDownloaded('decoder.onnx', 200);

        await persistence.clear('encoder.onnx');

        expect(persistence.getBytesDownloaded('encoder.onnx'), 0);
        expect(persistence.getBytesDownloaded('decoder.onnx'), 200);
      });
    });

    group('clearAll', () {
      test('removes all download state', () async {
        await persistence.setBytesDownloaded('encoder.onnx', 100);
        await persistence.setBytesDownloaded('model.gguf', 5000);
        await persistence.setComplete('model.gguf', complete: true);
        await persistence.setDownloadSkipped(skipped: true);

        await persistence.clearAll();

        expect(persistence.getBytesDownloaded('encoder.onnx'), 0);
        expect(persistence.getBytesDownloaded('model.gguf'), 0);
        expect(persistence.isComplete('model.gguf'), false);
        expect(persistence.wasDownloadSkipped(), false);
      });
    });

    group('downloadSkipped', () {
      test('defaults to false', () {
        expect(persistence.wasDownloadSkipped(), false);
      });

      test('round-trip: set skipped then check', () async {
        await persistence.setDownloadSkipped(skipped: true);
        expect(persistence.wasDownloadSkipped(), true);
      });

      test('can un-skip', () async {
        await persistence.setDownloadSkipped(skipped: true);
        await persistence.setDownloadSkipped(skipped: false);
        expect(persistence.wasDownloadSkipped(), false);
      });
    });
  });
}
