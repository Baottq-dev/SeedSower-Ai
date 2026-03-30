import 'package:seedsower_ai/core/constants/app_constants.dart';
import 'package:seedsower_ai/core/constants/model_manifest.dart';
import 'package:seedsower_ai/core/utils/device_info.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/prompt_templates.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/llama_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/slm_state.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/slm_repository.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_message.dart';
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
 ModelInfo? slmModelOverride,
 }) : _llamaService = llamaService,
 _storageService = storageService,
 _deviceTier = deviceTier,
 _slmModelOverride = slmModelOverride;

 final LlamaService _llamaService;
 final StorageService _storageService;
 final DeviceTier _deviceTier;

 /// If set, loads this model instead of the tier's default SLM.
 /// Used for cloud-mode offline fallback (Qwen3-0.6B).
 final ModelInfo? _slmModelOverride;

 /// Accumulated conversation history seeded from a restored session.
 /// Re-injected into llamadart's prompt on every [chat] call so the
 /// model has full context after loading a previous session.
 List<ChatMessage> _seededHistory = [];

 @override
 SlmState get state => _llamaService.state;

 @override
 Stream<SlmState> get stateStream => _llamaService.stateStream;

 @override
 Future<void> loadModel() async {
 final manifest = getManifestForTier(_deviceTier);
 final slm = _slmModelOverride ?? manifest.slmModel;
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
 final isLocalFallback = _slmModelOverride != null;
 final String effectiveSystem;
 if (isLocalFallback) {
   if (systemPrompt == null ||
       systemPrompt.startsWith('Bạn là gia sư tiếng Anh thân thiện')) {
     effectiveSystem = PromptTemplates.conversationRoleplayLocal;
   } else {
     effectiveSystem = systemPrompt;
   }
 } else {
   effectiveSystem = systemPrompt ?? PromptTemplates.conversationRoleplay;
 }
 return _llamaService.generateStream(
 prompt,
 systemPrompt: effectiveSystem,
 topP: isLocalFallback ? AppConstants.slmLocalTopP : AppConstants.slmDefaultTopP,
 );
 }

 @override
 Stream<String> chat(String userMessage, {String? systemPrompt}) {
 // Local small models (Qwen3-0.6B) need adjusted sampling and a shorter
 // system prompt to reduce repetition and improve instruction following.
 //
 // IMPORTANT: We always use conversationRoleplayLocal for the 0.6B model
 // regardless of what the caller passes — the cloud prompt (~600 tokens,
 // complex rules, few-shot examples) is far too long for a 0.6B model and
 // causes it to echo/paraphrase the instructions instead of following them.
 // For mission roleplay (a shorter, self-contained prompt), we pass through
 // unchanged since it contains context the model needs.
 final isLocalFallback = _slmModelOverride != null;
 final String effectiveSystem;
 if (isLocalFallback) {
   // Always use the local-optimised prompt for chat. The cloud prompt
   // (~600 tokens) is too complex for a 0.6B model — it echoes the
   // instructions instead of following them. Mission prompts (which start
   // differently) are passed through unchanged since they carry task context.
   if (systemPrompt == null ||
       systemPrompt.startsWith('Bạn là gia sư tiếng Anh thân thiện')) {
     effectiveSystem = PromptTemplates.conversationRoleplayLocal;
   } else {
     effectiveSystem = systemPrompt;
   }
 } else {
   effectiveSystem = systemPrompt ?? PromptTemplates.conversationRoleplay;
 }
 final topP = isLocalFallback
     ? AppConstants.slmLocalTopP
     : AppConstants.slmDefaultTopP;
 final repeatPenalty = isLocalFallback
     ? AppConstants.slmLocalRepeatPenalty
     : 1.1;
 final maxTokens = isLocalFallback
     ? AppConstants.slmLocalMaxTokens
     : AppConstants.slmDefaultMaxTokens;

 // When a session was restored, prepend the seeded history so llamadart
 // has the full context. Cleared on resetChat().
 if (_seededHistory.isNotEmpty) {
 final historyTexts = _buildHistoryTexts(_seededHistory);
 final combinedInput =
 '$historyTexts\n\nUser: $userMessage\nBot:';
 return _llamaService.chat(
   combinedInput,
   systemPrompt: effectiveSystem,
   topP: topP,
   repeatPenalty: repeatPenalty,
   maxTokens: maxTokens,
 );
 }

 return _llamaService.chat(
   userMessage,
   systemPrompt: effectiveSystem,
   topP: topP,
   repeatPenalty: repeatPenalty,
   maxTokens: maxTokens,
 );
 }

 @override
 Future<void> seedHistory(List<ChatMessage> messages, {String? systemPrompt}) async {
 _seededHistory = messages;
 if (messages.isEmpty) return;

 final historyText = _buildHistoryTexts(messages.take(20).toList());
 final seedPrompt =
 'Đoạn hội thoại trước đó:\n$historyText\n\n(Bot sẽ tiếp tục đoạn hội thoại này.)';

 // Send through chat() so llamadart processes it and stores in its KV cache.
 // Drain the stream silently — we only want to prime the context.
 await for (final _ in _llamaService.chat(
 seedPrompt,
 systemPrompt: systemPrompt ?? PromptTemplates.conversationRoleplay,
 )) {
 // Drain — no surface response to the user.
 }
 }

 /// Builds a condensed history string from [messages] for injection into
 /// llamadart's prompt. Takes at most the last 20 messages to stay within
 /// the token budget of small models.
 String _buildHistoryTexts(List<ChatMessage> messages) {
 final lines = <String>[];
 for (final msg in messages) {
 if (msg is StudentMessage) {
 lines.add('User: ${msg.text}');
 } else if (msg is AiMessage) {
 lines.add('Bot: ${msg.text}');
 }
 // SystemMessage is skipped — no conversational value.
 }
 return lines.join('\n');
 }

 @override
 void resetChat() {
 _llamaService.resetChatHistory();
 _seededHistory = [];
 }

 @override
 Future<void> dispose() => _llamaService.dispose();
}
