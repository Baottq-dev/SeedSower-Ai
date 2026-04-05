import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seedsower_ai/core/constants/app_constants.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/cloud_llm_service.dart';
import 'package:seedsower_ai/features/onboarding/presentation/providers/model_download_provider.dart';
import 'package:seedsower_ai/features/vision/data/services/vision_service.dart';

/// Vision-capable cloud providers (only models that support image input).
///
/// Fallback chain: Gemini 2.5 Flash Lite (primary, best quality) →
/// OpenRouter nvidia/nemotron-nano-12b-v2-vl:free (fallback).
///
/// Groq is NOT in the chain — their vision models (llama-3.2-*-vision-preview)
/// were deprecated and are no longer available as of 2026-04.
final visionServiceProvider = Provider<VisionService>((ref) {
  final providers = <CloudLlmProvider>[
    if (AppConstants.geminiApiKey.isNotEmpty)
      const CloudLlmProvider(
        name: 'gemini',
        baseUrl:
            'https://generativelanguage.googleapis.com/v1beta/openai/chat/completions',
        apiKey: AppConstants.geminiApiKey,
        model: 'gemini-2.5-flash-lite',
      ),
    if (AppConstants.openRouterApiKey.isNotEmpty)
      const CloudLlmProvider(
        name: 'openrouter',
        baseUrl: 'https://openrouter.ai/api/v1/chat/completions',
        apiKey: AppConstants.openRouterApiKey,
        // Only free vision model on OpenRouter. It's a reasoning model —
        // VisionService adds a system prompt to suppress chain-of-thought
        // and post-processes the response to extract clean CSV output.
        model: 'nvidia/nemotron-nano-12b-v2-vl:free',
        extraHeaders: {'HTTP-Referer': 'https://seedsower.ai'},
      ),
  ];

  final dio = Dio(BaseOptions(
    connectTimeout: AppConstants.cloudConnectTimeout,
    receiveTimeout: const Duration(seconds: 45),
  ));

  return VisionService(
    dio: dio,
    visionProviders: providers,
    connectivity: ref.watch(connectivityServiceProvider),
  );
});
