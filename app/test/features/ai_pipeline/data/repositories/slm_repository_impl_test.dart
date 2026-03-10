import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:seedsower_ai/core/constants/app_constants.dart';
import 'package:seedsower_ai/core/constants/model_manifest.dart';
import 'package:seedsower_ai/core/utils/device_info.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/repositories/slm_repository_impl.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/llama_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/slm_state.dart';
import 'package:seedsower_ai/features/onboarding/data/services/storage_service.dart';

// -- Mocks --

class MockLlamaService extends Mock implements LlamaService {}

class MockStorageService extends Mock implements StorageService {}

void main() {
  late MockLlamaService mockLlamaService;
  late MockStorageService mockStorageService;
  late SlmRepositoryImpl repo;

  setUp(() {
    mockLlamaService = MockLlamaService();
    mockStorageService = MockStorageService();
    repo = SlmRepositoryImpl(
      llamaService: mockLlamaService,
      storageService: mockStorageService,
      deviceTier: DeviceTier.tier1Standard,
    );
  });

  // ------------------------------------------------------------------
  // state
  // ------------------------------------------------------------------

  group('state delegation', () {
    test('state delegates to LlamaService', () {
      when(() => mockLlamaService.state).thenReturn(const SlmReady());
      expect(repo.state, isA<SlmReady>());
    });
  });

  // ------------------------------------------------------------------
  // loadModel
  // ------------------------------------------------------------------

  group('loadModel', () {
    test('resolves correct file path and tier config for Tier 1', () async {
      final manifest = getManifestForTier(DeviceTier.tier1Standard);
      final expectedFileName = manifest.slmModel.files.first.fileName;

      when(() => mockStorageService.getModelFilePath(
            AiModelType.slm,
            expectedFileName,
          )).thenAnswer((_) async => '/data/models/slm/$expectedFileName');

      when(() => mockLlamaService.loadModel(
            any(),
            contextSize: any(named: 'contextSize'),
            gpuLayers: any(named: 'gpuLayers'),
            batchSize: any(named: 'batchSize'),
          )).thenAnswer((_) async {});

      await repo.loadModel();

      final config = AppConstants.slmConfigForTier(DeviceTier.tier1Standard);

      verify(() => mockLlamaService.loadModel(
            '/data/models/slm/$expectedFileName',
            contextSize: config.contextSize,
            gpuLayers: config.gpuLayers,
            batchSize: config.batchSize,
          )).called(1);
    });

    test('uses Tier 3 config for low-RAM device', () async {
      final tier3Repo = SlmRepositoryImpl(
        llamaService: mockLlamaService,
        storageService: mockStorageService,
        deviceTier: DeviceTier.tier3Basic,
      );

      final manifest = getManifestForTier(DeviceTier.tier3Basic);
      final expectedFileName = manifest.slmModel.files.first.fileName;

      when(() => mockStorageService.getModelFilePath(
            AiModelType.slm,
            expectedFileName,
          )).thenAnswer((_) async => '/data/models/slm/$expectedFileName');

      when(() => mockLlamaService.loadModel(
            any(),
            contextSize: any(named: 'contextSize'),
            gpuLayers: any(named: 'gpuLayers'),
            batchSize: any(named: 'batchSize'),
          )).thenAnswer((_) async {});

      await tier3Repo.loadModel();

      final config = AppConstants.slmConfigForTier(DeviceTier.tier3Basic);

      verify(() => mockLlamaService.loadModel(
            any(),
            contextSize: config.contextSize,
            gpuLayers: config.gpuLayers,
            batchSize: config.batchSize,
          )).called(1);
    });
  });

  // ------------------------------------------------------------------
  // unloadModel
  // ------------------------------------------------------------------

  group('unloadModel', () {
    test('delegates to LlamaService', () async {
      when(() => mockLlamaService.unloadModel()).thenAnswer((_) async {});

      await repo.unloadModel();

      verify(() => mockLlamaService.unloadModel()).called(1);
    });
  });

  // ------------------------------------------------------------------
  // generateResponse
  // ------------------------------------------------------------------

  group('generateResponse', () {
    test('delegates to LlamaService.generateStream', () async {
      when(() => mockLlamaService.generateStream(
            any(),
            systemPrompt: any(named: 'systemPrompt'),
          )).thenAnswer(
        (_) => Stream.fromIterable(['Hello', ' there']),
      );

      final tokens = await repo.generateResponse('Hi').toList();

      expect(tokens, ['Hello', ' there']);
    });

    test('passes custom systemPrompt', () async {
      when(() => mockLlamaService.generateStream(
            any(),
            systemPrompt: any(named: 'systemPrompt'),
          )).thenAnswer(
        (_) => Stream.fromIterable(['OK']),
      );

      await repo
          .generateResponse('Fix this', systemPrompt: 'Custom prompt')
          .toList();

      verify(() => mockLlamaService.generateStream(
            'Fix this',
            systemPrompt: 'Custom prompt',
          )).called(1);
    });
  });

  // ------------------------------------------------------------------
  // chat
  // ------------------------------------------------------------------

  group('chat', () {
    test('delegates to LlamaService.chat', () async {
      when(() => mockLlamaService.chat(
            any(),
            systemPrompt: any(named: 'systemPrompt'),
          )).thenAnswer(
        (_) => Stream.fromIterable(['response']),
      );

      final tokens = await repo.chat('Hello').toList();

      expect(tokens, ['response']);
    });
  });

  // ------------------------------------------------------------------
  // resetChat
  // ------------------------------------------------------------------

  group('resetChat', () {
    test('delegates to LlamaService.resetChatHistory', () {
      when(() => mockLlamaService.resetChatHistory()).thenReturn(null);

      repo.resetChat();

      verify(() => mockLlamaService.resetChatHistory()).called(1);
    });
  });

  // ------------------------------------------------------------------
  // dispose
  // ------------------------------------------------------------------

  group('dispose', () {
    test('delegates to LlamaService.dispose', () async {
      when(() => mockLlamaService.dispose()).thenAnswer((_) async {});

      await repo.dispose();

      verify(() => mockLlamaService.dispose()).called(1);
    });
  });
}
