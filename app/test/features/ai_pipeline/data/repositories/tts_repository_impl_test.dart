import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:seedsower_ai/core/constants/model_manifest.dart';
import 'package:seedsower_ai/core/utils/device_info.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/repositories/tts_repository_impl.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/kokoro_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/tts_state.dart';
import 'package:seedsower_ai/features/onboarding/data/services/storage_service.dart';

class MockKokoroService extends Mock implements KokoroService {}

class MockStorageService extends Mock implements StorageService {}

void main() {
  late MockKokoroService mockKokoro;
  late MockStorageService mockStorage;
  late TtsRepositoryImpl repo;

  setUp(() {
    mockKokoro = MockKokoroService();
    mockStorage = MockStorageService();
    repo = TtsRepositoryImpl(
      kokoroService: mockKokoro,
      storageService: mockStorage,
      deviceTier: DeviceTier.tier1Standard,
    );
  });

  group('state delegation', () {
    test('delegates to KokoroService', () {
      when(() => mockKokoro.state).thenReturn(const TtsReady());
      expect(repo.state, isA<TtsReady>());
    });
  });

  group('loadModel', () {
    test('resolves correct paths for Tier 1 Kokoro archive', () async {
      final manifest = getManifestForTier(DeviceTier.tier1Standard);
      final tts = manifest.ttsModel;
      final extractedDir = tts.archive!.extractedDirName;

      // Stub file path resolution for each extracted file
      when(() => mockStorage.getModelFilePath(
            AiModelType.tts,
            '$extractedDir/${tts.files[0].fileName}',
          )).thenAnswer((_) async => '/data/tts/$extractedDir/${tts.files[0].fileName}');
      when(() => mockStorage.getModelFilePath(
            AiModelType.tts,
            '$extractedDir/${tts.files[1].fileName}',
          )).thenAnswer((_) async => '/data/tts/$extractedDir/${tts.files[1].fileName}');
      when(() => mockStorage.getModelFilePath(
            AiModelType.tts,
            '$extractedDir/${tts.files[2].fileName}',
          )).thenAnswer((_) async => '/data/tts/$extractedDir/${tts.files[2].fileName}');
      when(() => mockStorage.getModelDirectory(AiModelType.tts))
          .thenAnswer((_) async => '/data/tts');

      when(() => mockKokoro.loadModel(
            modelPath: any(named: 'modelPath'),
            voicesPath: any(named: 'voicesPath'),
            tokensPath: any(named: 'tokensPath'),
            dataDirPath: any(named: 'dataDirPath'),
          )).thenAnswer((_) async {});

      await repo.loadModel();

      verify(() => mockKokoro.loadModel(
            modelPath: '/data/tts/$extractedDir/${tts.files[0].fileName}',
            voicesPath: '/data/tts/$extractedDir/${tts.files[1].fileName}',
            tokensPath: '/data/tts/$extractedDir/${tts.files[2].fileName}',
            dataDirPath: '/data/tts/$extractedDir/espeak-ng-data',
          )).called(1);
    });

    test('Tier 1 TTS model is an archive with extractedDirName', () {
      final manifest = getManifestForTier(DeviceTier.tier1Standard);
      expect(manifest.ttsModel.isArchive, isTrue);
      expect(manifest.ttsModel.archive!.extractedDirName, 'kokoro-int8-en-v0_19');
      expect(manifest.ttsModel.files.length, 3);
      expect(manifest.ttsModel.files[0].fileName, 'model.int8.onnx');
      expect(manifest.ttsModel.files[1].fileName, 'voices.bin');
      expect(manifest.ttsModel.files[2].fileName, 'tokens.txt');
    });
  });

  group('unloadModel', () {
    test('delegates to KokoroService', () async {
      when(() => mockKokoro.unloadModel()).thenAnswer((_) async {});
      await repo.unloadModel();
      verify(() => mockKokoro.unloadModel()).called(1);
    });
  });

  group('synthesize', () {
    test('delegates to KokoroService', () {
      final fakeSamples = Float32List.fromList([0.1, 0.2]);
      when(() => mockKokoro.synthesize(
            any(),
            speakerId: any(named: 'speakerId'),
            speed: any(named: 'speed'),
          )).thenReturn((fakeSamples, 24000));

      final (samples, sampleRate) = repo.synthesize('Hello');
      expect(samples, fakeSamples);
      expect(sampleRate, 24000);
    });
  });

  group('numSpeakers and sampleRate', () {
    test('delegates to KokoroService', () {
      when(() => mockKokoro.numSpeakers).thenReturn(11);
      when(() => mockKokoro.sampleRate).thenReturn(24000);

      expect(repo.numSpeakers, 11);
      expect(repo.sampleRate, 24000);
    });
  });

  group('dispose', () {
    test('delegates to KokoroService', () async {
      when(() => mockKokoro.dispose()).thenAnswer((_) async {});
      await repo.dispose();
      verify(() => mockKokoro.dispose()).called(1);
    });
  });
}
