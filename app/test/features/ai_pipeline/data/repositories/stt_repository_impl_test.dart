import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:seedsower_ai/core/constants/model_manifest.dart';
import 'package:seedsower_ai/core/utils/device_info.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/repositories/stt_repository_impl.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/audio_recorder_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/whisper_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/stt_state.dart';
import 'package:seedsower_ai/features/onboarding/data/services/storage_service.dart';

class MockWhisperService extends Mock implements WhisperService {}

class MockAudioRecorderService extends Mock implements AudioRecorderService {}

class MockStorageService extends Mock implements StorageService {}

void main() {
  late MockWhisperService mockWhisper;
  late MockAudioRecorderService mockRecorder;
  late MockStorageService mockStorage;
  late SttRepositoryImpl repo;

  setUp(() {
    mockWhisper = MockWhisperService();
    mockRecorder = MockAudioRecorderService();
    mockStorage = MockStorageService();
    repo = SttRepositoryImpl(
      whisperService: mockWhisper,
      audioRecorderService: mockRecorder,
      storageService: mockStorage,
      deviceTier: DeviceTier.tier1Standard,
    );
  });

  group('state delegation', () {
    test('state delegates to WhisperService', () {
      when(() => mockWhisper.state).thenReturn(const SttReady());
      expect(repo.state, isA<SttReady>());
    });
  });

  group('loadModel', () {
    test('resolves correct file paths for Tier 1 STT', () async {
      final manifest = getManifestForTier(DeviceTier.tier1Standard);
      final stt = manifest.sttModel;

      // Stub file path resolution for all 4 STT files (encoder, decoder, tokens, vad)
      for (final file in stt.files) {
        when(() => mockStorage.getModelFilePath(AiModelType.stt, file.fileName))
            .thenAnswer((_) async => '/data/models/stt/${file.fileName}');
      }

      when(() => mockWhisper.loadModel(
            encoderPath: any(named: 'encoderPath'),
            decoderPath: any(named: 'decoderPath'),
            tokensPath: any(named: 'tokensPath'),
            vadModelPath: any(named: 'vadModelPath'),
          )).thenAnswer((_) async {});

      await repo.loadModel();

      verify(() => mockWhisper.loadModel(
            encoderPath: '/data/models/stt/${stt.files[0].fileName}',
            decoderPath: '/data/models/stt/${stt.files[1].fileName}',
            tokensPath: '/data/models/stt/${stt.files[2].fileName}',
            vadModelPath: '/data/models/stt/${stt.files[3].fileName}',
          )).called(1);
    });

    test('STT model has 4 files (encoder, decoder, tokens, vad)', () {
      final manifest = getManifestForTier(DeviceTier.tier1Standard);
      expect(manifest.sttModel.files.length, 4);
      expect(manifest.sttModel.files[3].fileName, 'silero_vad.onnx');
    });
  });

  group('unloadModel', () {
    test('delegates to WhisperService', () async {
      when(() => mockWhisper.unloadModel()).thenAnswer((_) async {});
      await repo.unloadModel();
      verify(() => mockWhisper.unloadModel()).called(1);
    });
  });

  group('hasPermission', () {
    test('delegates to AudioRecorderService', () async {
      when(() => mockRecorder.hasPermission()).thenAnswer((_) async => true);
      expect(await repo.hasPermission(), isTrue);
    });
  });

  group('dispose', () {
    test('disposes both services', () async {
      when(() => mockRecorder.dispose()).thenAnswer((_) async {});
      when(() => mockWhisper.dispose()).thenAnswer((_) async {});

      await repo.dispose();

      verify(() => mockRecorder.dispose()).called(1);
      verify(() => mockWhisper.dispose()).called(1);
    });
  });
}
