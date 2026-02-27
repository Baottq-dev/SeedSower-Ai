import 'package:flutter_test/flutter_test.dart';
import 'package:seedsower_ai/core/constants/model_manifest.dart';
import 'package:seedsower_ai/core/utils/device_info.dart';

void main() {
  group('getManifestForTier', () {
    test('tier1Standard returns Tier1Manifest', () {
      final manifest = getManifestForTier(DeviceTier.tier1Standard);
      expect(manifest, isA<Tier1Manifest>());
      expect(manifest.tier, DeviceTier.tier1Standard);
    });

    test('tier2Optimal returns Tier2Manifest', () {
      final manifest = getManifestForTier(DeviceTier.tier2Optimal);
      expect(manifest, isA<Tier2Manifest>());
      expect(manifest.tier, DeviceTier.tier2Optimal);
    });

    test('tier3Basic returns Tier3Manifest', () {
      final manifest = getManifestForTier(DeviceTier.tier3Basic);
      expect(manifest, isA<Tier3Manifest>());
      expect(manifest.tier, DeviceTier.tier3Basic);
    });

    test('unsupported falls back to Tier3Manifest', () {
      final manifest = getManifestForTier(DeviceTier.unsupported);
      expect(manifest, isA<Tier3Manifest>());
    });
  });

  group('Tier1Manifest', () {
    const manifest = Tier1Manifest();

    test('has exactly 3 models ordered TTS → STT → SLM', () {
      final models = manifest.allModels;
      expect(models.length, 3);
      expect(models[0].type, AiModelType.tts);
      expect(models[1].type, AiModelType.stt);
      expect(models[2].type, AiModelType.slm);
    });

    test('totalDownloadSizeBytes equals sum of all models', () {
      expect(
        manifest.totalDownloadSizeBytes,
        manifest.sttModel.fileSizeBytes +
            manifest.slmModel.fileSizeBytes +
            manifest.ttsModel.fileSizeBytes,
      );
    });

    test('peakRamBytes < 4.3GB (6GB device constraint)', () {
      final maxRam = 4.3 * 1024 * 1024 * 1024;
      expect(manifest.peakRamBytes, lessThan(maxRam.toInt()));
    });

    test('SLM uses Qwen3-4B Q4_K_M', () {
      expect(manifest.slmModel.name, contains('Q4_K_M'));
      expect(manifest.slmModel.fileName, contains('q4_k_m'));
    });

    test('all models have non-empty fileName', () {
      for (final model in manifest.allModels) {
        expect(model.fileName, isNotEmpty);
      }
    });

    test('all models have non-empty name and description', () {
      for (final model in manifest.allModels) {
        expect(model.name, isNotEmpty);
        expect(model.description, isNotEmpty);
      }
    });
  });

  group('Tier2Manifest', () {
    const manifest = Tier2Manifest();

    test('SLM uses Q5_K_M (different from Tier1)', () {
      expect(manifest.slmModel.name, contains('Q5_K_M'));
    });

    test('SLM file size is larger than Tier1', () {
      const tier1 = Tier1Manifest();
      expect(
        manifest.slmModel.fileSizeBytes,
        greaterThan(tier1.slmModel.fileSizeBytes),
      );
    });
  });

  group('Tier3Manifest', () {
    const manifest = Tier3Manifest();

    test('SLM uses Qwen3-0.6B (not Qwen3-4B)', () {
      expect(manifest.slmModel.name, contains('0.6B'));
    });

    test('peakRamBytes < 2.5GB (4GB device constraint)', () {
      final maxRam = 2.5 * 1024 * 1024 * 1024;
      expect(manifest.peakRamBytes, lessThan(maxRam.toInt()));
    });

    test('STT uses Whisper Tiny (not Small)', () {
      expect(manifest.sttModel.name, contains('Tiny'));
    });

    test('total download size much smaller than Tier1', () {
      const tier1 = Tier1Manifest();
      expect(
        manifest.totalDownloadSizeBytes,
        lessThan(tier1.totalDownloadSizeBytes),
      );
    });
  });

  group('ModelInfo', () {
    test('fileSizeMb computes correctly', () {
      const model = ModelInfo(
        name: 'test',
        type: AiModelType.stt,
        fileName: 'test.onnx',
        downloadUrl: '',
        fileSizeBytes: 300 * 1024 * 1024,
        sha256Hash: '',
        requiredRamBytes: 500 * 1024 * 1024,
        description: 'test model',
      );
      expect(model.fileSizeMb, closeTo(300.0, 0.01));
    });

    test('requiredRamGb computes correctly', () {
      const model = ModelInfo(
        name: 'test',
        type: AiModelType.slm,
        fileName: 'test.gguf',
        downloadUrl: '',
        fileSizeBytes: 2500 * 1024 * 1024,
        sha256Hash: '',
        requiredRamBytes: 3 * 1024 * 1024 * 1024,
        description: 'test model',
      );
      expect(model.requiredRamGb, closeTo(3.0, 0.01));
    });
  });
}
