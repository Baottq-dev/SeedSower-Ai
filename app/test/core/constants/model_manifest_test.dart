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

    test('has exactly 3 models ordered TTS -> STT -> SLM', () {
      final models = manifest.allModels;
      expect(models.length, 3);
      expect(models[0].type, AiModelType.tts);
      expect(models[1].type, AiModelType.stt);
      expect(models[2].type, AiModelType.slm);
    });

    test('totalDownloadSizeBytes equals sum of all models', () {
      expect(
        manifest.totalDownloadSizeBytes,
        manifest.sttModel.downloadSizeBytes +
            manifest.slmModel.downloadSizeBytes +
            manifest.ttsModel.downloadSizeBytes,
      );
    });

    test('peakRamBytes < 4.3GB (6GB device constraint)', () {
      final maxRam = 4.3 * 1024 * 1024 * 1024;
      expect(manifest.peakRamBytes, lessThan(maxRam.toInt()));
    });

    test('SLM uses Qwen3-4B Q4_K_M', () {
      expect(manifest.slmModel.name, contains('Q4_K_M'));
      expect(manifest.slmModel.files.first.fileName, contains('Q4_K_M'));
    });

    test('STT has 4 files (encoder + decoder + tokens + vad)', () {
      expect(manifest.sttModel.files.length, 4);
      expect(manifest.sttModel.isArchive, false);
    });

    test('SLM has 1 file (single GGUF)', () {
      expect(manifest.slmModel.files.length, 1);
      expect(manifest.slmModel.isArchive, false);
    });

    test('TTS is an archive download', () {
      expect(manifest.ttsModel.isArchive, true);
      expect(manifest.ttsModel.archive!.extractedDirName, isNotEmpty);
    });

    test('TTS download size is archive size, not sum of files', () {
      // Archive is 98MB, but extracted files total ~94MB
      expect(manifest.ttsModel.downloadSizeBytes,
          manifest.ttsModel.archive!.fileSizeBytes);
    });

    test('all models have non-empty name and description', () {
      for (final model in manifest.allModels) {
        expect(model.name, isNotEmpty);
        expect(model.description, isNotEmpty);
      }
    });

    test('all files have non-empty fileName', () {
      for (final model in manifest.allModels) {
        for (final file in model.files) {
          expect(file.fileName, isNotEmpty);
        }
      }
    });

    test('STT and SLM files have download URLs', () {
      for (final file in manifest.sttModel.files) {
        expect(file.downloadUrl, isNotEmpty);
      }
      for (final file in manifest.slmModel.files) {
        expect(file.downloadUrl, isNotEmpty);
      }
    });
  });

  group('Tier2Manifest', () {
    const manifest = Tier2Manifest();

    test('SLM uses Q5_K_M (different from Tier1)', () {
      expect(manifest.slmModel.name, contains('Q5_K_M'));
    });

    test('SLM download size is larger than Tier1', () {
      const tier1 = Tier1Manifest();
      expect(
        manifest.slmModel.downloadSizeBytes,
        greaterThan(tier1.slmModel.downloadSizeBytes),
      );
    });

    test('TTS uses FP32 Kokoro (higher quality than Tier1 INT8)', () {
      expect(manifest.ttsModel.name, contains('FP32'));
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
    test('downloadSizeMb computes correctly for single-file model', () {
      const model = ModelInfo(
        name: 'test',
        type: AiModelType.slm,
        files: [
          ModelFileEntry(
            fileName: 'test.gguf',
            downloadUrl: '',
            fileSizeBytes: 300 * 1024 * 1024,
            sha256Hash: '',
          ),
        ],
        requiredRamBytes: 500 * 1024 * 1024,
        description: 'test model',
      );
      expect(model.downloadSizeMb, closeTo(300.0, 0.01));
    });

    test('downloadSizeBytes uses archive size when archive is present', () {
      const model = ModelInfo(
        name: 'test archive',
        type: AiModelType.tts,
        files: [
          ModelFileEntry(
            fileName: 'model.onnx',
            downloadUrl: '',
            fileSizeBytes: 88 * 1024 * 1024,
            sha256Hash: '',
          ),
        ],
        archive: ArchiveInfo(
          downloadUrl: 'https://example.com/archive.tar.bz2',
          fileSizeBytes: 50 * 1024 * 1024,
          sha256Hash: 'abc',
          extractedDirName: 'extracted',
        ),
        requiredRamBytes: 150 * 1024 * 1024,
        description: 'archived model',
      );
      // downloadSizeBytes should be the archive size, not file size
      expect(model.downloadSizeBytes, 50 * 1024 * 1024);
      expect(model.diskSizeBytes, 88 * 1024 * 1024);
      expect(model.isArchive, true);
    });

    test('requiredRamGb computes correctly', () {
      const model = ModelInfo(
        name: 'test',
        type: AiModelType.slm,
        files: [
          ModelFileEntry(
            fileName: 'test.gguf',
            downloadUrl: '',
            fileSizeBytes: 2500 * 1024 * 1024,
            sha256Hash: '',
          ),
        ],
        requiredRamBytes: 3 * 1024 * 1024 * 1024,
        description: 'test model',
      );
      expect(model.requiredRamGb, closeTo(3.0, 0.01));
    });
  });
}
