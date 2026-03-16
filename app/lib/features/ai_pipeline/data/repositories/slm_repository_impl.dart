import 'package:seedsower_ai/core/constants/app_constants.dart';
import 'package:seedsower_ai/core/constants/model_manifest.dart';
import 'package:seedsower_ai/core/utils/device_info.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/prompt_templates.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/llama_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/slm_state.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/slm_repository.dart';
import 'package:seedsower_ai/features/onboarding/data/services/storage_service.dart';

/// Concrete [SlmRepository] backed by [LlamaService].
///
/// Resolves the correct GGUF path and tier-specific config before
/// delegating to [LlamaService] for inference.
class SlmRepositoryImpl implements SlmRepository {
  SlmRepositoryImpl({
    required LlamaService llamaService,
    required StorageService storageService,
    required DeviceTier deviceTier,
  })  : _llamaService = llamaService,
        _storageService = storageService,
        _deviceTier = deviceTier;

  final LlamaService _llamaService;
  final StorageService _storageService;
  final DeviceTier _deviceTier;

  @override
  SlmState get state => _llamaService.state;

  @override
  Stream<SlmState> get stateStream => _llamaService.stateStream;

  @override
  Future<void> loadModel() async {
    final manifest = getManifestForTier(_deviceTier);
    final slm = manifest.slmModel;
    final modelPath = await _storageService.getModelFilePath(
      AiModelType.slm,
      slm.files.first.fileName,
    );

    final config = AppConstants.slmConfigForTier(_deviceTier);

    await _llamaService.loadModel(
      modelPath,
      contextSize: config.contextSize,
      gpuLayers: config.gpuLayers,
      batchSize: config.batchSize,
    );
  }

  @override
  Future<void> unloadModel() => _llamaService.unloadModel();

  @override
  Stream<String> generateResponse(
    String prompt, {
    String? systemPrompt,
  }) {
    return _llamaService.generateStream(
      prompt,
      systemPrompt: systemPrompt ?? PromptTemplates.conversationRoleplay,
    );
  }

  @override
  Stream<String> chat(String userMessage, {String? systemPrompt}) {
    return _llamaService.chat(
      userMessage,
      systemPrompt: systemPrompt ?? PromptTemplates.conversationRoleplay,
    );
  }

  @override
  void resetChat() => _llamaService.resetChatHistory();

  @override
  Future<void> dispose() => _llamaService.dispose();
}
