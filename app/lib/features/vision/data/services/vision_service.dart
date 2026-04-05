import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:dio/dio.dart';
import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/cloud_llm_service.dart';
import 'package:seedsower_ai/features/onboarding/data/services/connectivity_service.dart';

/// Sends an image to a vision-capable cloud API and returns a text description
/// of the objects in the image.
///
/// Uses the OpenAI-compatible multimodal message format supported by Gemini
/// and OpenRouter. Falls back between providers on 429/auth/network errors,
/// identical to [CloudLlmService]'s rotation strategy.
///
/// This service does NOT modify the SLM pipeline — it is a standalone
/// preprocessing step: image → text description.
class VisionService {
  VisionService({
    required Dio dio,
    required List<CloudLlmProvider> visionProviders,
    required ConnectivityService connectivity,
  })  : _dio = dio,
        _providers = List.unmodifiable(visionProviders),
        _connectivity = connectivity;

  final Dio _dio;
  final List<CloudLlmProvider> _providers;
  final ConnectivityService _connectivity;

  static const _visionPrompt =
      'List every distinct object you can identify in this image. '
      'For each object, give a short English name. '
      'Reply with ONLY a comma-separated list, nothing else. '
      'Example: apple, pencil, water bottle, notebook';

  /// Describes the objects visible in [imageFile].
  ///
  /// Throws [NoConnection] when offline, [AllProvidersExhausted] when every
  /// vision provider fails, or [VisionFailed] on unexpected errors.
  Future<String> describeImage(File imageFile) async {
    print('[Vision] describeImage start, providers=${_providers.length}');

    final hasNet = await _connectivity.hasConnection();
    if (!hasNet) {
      print('[Vision] No internet connection');
      throw const NoConnection();
    }
    if (_providers.isEmpty) {
      print('[Vision] No providers configured — check GEMINI_API_KEY / OPENROUTER_API_KEY in .env');
      throw const AllProvidersExhausted();
    }

    // Base64-encode the image on an isolate to avoid blocking the UI thread.
    final base64Image = await Isolate.run(() {
      final bytes = imageFile.readAsBytesSync();
      return base64Encode(bytes);
    });

    print('[Vision] base64 length=${base64Image.length} (~${(base64Image.length * 3 / 4 / 1024).round()} KB)');

    final messages = [
      {
        'role': 'user',
        'content': [
          {
            'type': 'image_url',
            'image_url': {
              'url': 'data:image/jpeg;base64,$base64Image',
            },
          },
          {
            'type': 'text',
            'text': _visionPrompt,
          },
        ],
      },
    ];

    for (final provider in _providers) {
      try {
        print('[Vision] trying provider=${provider.name} model=${provider.model}');
        final description = await _requestFromProvider(provider, messages);
        if (description.isNotEmpty) {
          print('[Vision] ${provider.name} OK: $description');
          return description;
        }
        print('[Vision] ${provider.name} returned empty, trying next');
      } on ApiRateLimited {
        print('[Vision] ${provider.name} 429 rate-limited, trying next');
        continue;
      } on ApiAuthFailed {
        print('[Vision] ${provider.name} 401/403 auth failed, trying next');
        continue;
      } on DioException catch (e) {
        print('[Vision] ${provider.name} DioException type=${e.type} msg=${e.message} error=${e.error} response=${e.response?.statusCode}');
        continue;
      } catch (e) {
        print('[Vision] ${provider.name} unexpected error: $e, trying next');
        continue;
      }
    }

    print('[Vision] All providers exhausted');
    throw const AllProvidersExhausted();
  }

  /// Sends a non-streaming vision request to a single provider.
  Future<String> _requestFromProvider(
    CloudLlmProvider provider,
    List<Map<String, Object>> messages,
  ) async {
    // Use <dynamic> to avoid Dio auto-casting the JSON response to Map —
    // some providers (Gemini) may return a List at the top level on error.
    final response = await _dio.post<dynamic>(
      provider.baseUrl,
      options: Options(
        headers: {
          'Authorization': 'Bearer ${provider.apiKey}',
          'Content-Type': 'application/json',
          ...provider.extraHeaders,
        },
        // base64 images can be several hundred KB — give the upload more time.
        sendTimeout: const Duration(seconds: 45),
        receiveTimeout: const Duration(seconds: 30),
        // Accept all status codes so our code handles 429/401/404 instead of
        // Dio throwing a DioException before we can inspect the status.
        validateStatus: (status) => true,
      ),
      // Explicit jsonEncode avoids Dio's nested-Map serialization bug with
      // large base64 strings (can produce DioExceptionType.unknown on Android).
      data: jsonEncode({
        'model': provider.model,
        'messages': messages,
        'max_tokens': 600,
        'stream': false,
      }),
    );

    final statusCode = response.statusCode ?? 0;
    print('[Vision] ${provider.name} HTTP $statusCode');
    if (statusCode == 429) {
      throw const ApiRateLimited();
    }
    if (statusCode == 401 || statusCode == 403) {
      throw ApiAuthFailed(providerName: provider.name);
    }
    if (statusCode < 200 || statusCode >= 300) {
      print('[Vision] ${provider.name} HTTP $statusCode body=${response.data}');
      throw DioException(
        requestOptions: response.requestOptions,
        message: '${provider.name} returned HTTP $statusCode',
      );
    }

    // Safely cast — the top-level JSON should be a Map for success responses.
    final raw = response.data;
    if (raw == null) {
      print('[Vision] ${provider.name} response.data is null');
      return '';
    }
    final data = raw is Map<String, dynamic> ? raw : null;
    if (data == null) {
      print('[Vision] ${provider.name} unexpected response type: ${raw.runtimeType} body=$raw');
      return '';
    }

    print('[Vision] ${provider.name} raw body keys=${data.keys.toList()}');

    // OpenAI-compatible response: choices[0].message.content
    final choices = data['choices'] as List<dynamic>?;
    if (choices == null || choices.isEmpty) {
      print('[Vision] ${provider.name} no choices in response: $data');
      return '';
    }

    final choice = choices[0] as Map<String, dynamic>?;
    final message = choice?['message'] as Map<String, dynamic>?;
    // Non-streaming: choices[0].message.content
    // Reasoning models (e.g. nemotron) may return content=null but put the
    // actual text in choices[0].message.reasoning instead.
    final content = message?['content'] as String?;
    final reasoning = message?['reasoning'] as String?;
    final responseText = (content?.isNotEmpty == true ? content : reasoning)?.trim();
    if (responseText == null || responseText.isEmpty) {
      print('[Vision] ${provider.name} choice[0]=$choice');
      return '';
    }
    final result = _extractCsvObjects(responseText);
    if (result.isEmpty) {
      print('[Vision] ${provider.name} could not extract CSV from: ${responseText.substring(0, responseText.length.clamp(0, 200))}');
    }
    return result;
  }

  /// Extracts a clean comma-separated object list from [text].
  ///
  /// Reasoning models (e.g. nemotron) output chain-of-thought before the
  /// final answer. Strategy:
  /// 1. Scan lines from the END — the final answer is usually at the bottom.
  ///    Accept a line if it looks like CSV (has commas, items ≤4 words each,
  ///    no sentence preamble like "I " or "So ").
  /// 2. Scan for comma-separated sequences anywhere in the text — handles
  ///    cases where the answer is embedded mid-paragraph.
  /// 3. If still nothing, extract nouns following "a/an/the" — concrete nouns
  ///    that appeared in object-identifying context.
  String _extractCsvObjects(String text) {
    final lines = text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();

    // Pass 1: find a clean CSV line scanning from the end.
    for (var i = lines.length - 1; i >= 0; i--) {
      final line = lines[i];
      if (!line.contains(',')) continue;
      if (line.length > 250) continue;

      // Reject lines that start with reasoning/preamble phrases.
      final lower = line.toLowerCase();
      if (lower.startsWith('i ') ||
          lower.startsWith("i'd ") ||
          lower.startsWith('so ') ||
          lower.startsWith('let ') ||
          lower.startsWith('okay') ||
          lower.startsWith('sure') ||
          lower.startsWith('here') ||
          lower.startsWith('next') ||
          lower.startsWith('then') ||
          lower.startsWith('also') ||
          lower.startsWith('there') ||
          lower.startsWith('the image') ||
          lower.startsWith('in this') ||
          lower.startsWith('this image')) continue;

      // Check that most comma-separated items are ≤4 words (real object names).
      final items = line.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
      if (items.length < 2) continue;
      // Reject any item that contains an apostrophe — real object names don't
      // have contractions like "there's" or possessives.
      if (items.any((s) => s.contains("'"))) continue;
      final shortItems = items.where((s) => s.split(' ').length <= 4).length;
      if (shortItems < items.length * 0.6) continue; // majority must be short

      final cleaned = line.replaceAll(RegExp(r'[.!?]$'), '').trim();
      if (cleaned.isNotEmpty) return cleaned;
    }

    // Pass 2: find any comma-separated sequence of short phrases in the text.
    // Pattern: 2+ items separated by commas, each item 1-4 words.
    final csvPattern = RegExp(
      r'([A-Za-z][a-z ]{1,30})(?:,\s*[A-Za-z][a-z ]{1,30}){1,}',
    );
    final csvMatches = csvPattern.allMatches(text).toList();
    if (csvMatches.isNotEmpty) {
      // Take the longest match (most objects).
      final best = csvMatches.reduce((a, b) => a.group(0)!.length >= b.group(0)!.length ? a : b);
      final candidate = best.group(0)!.trim();
      // Reject if it looks like it's from the prompt itself.
      if (!candidate.toLowerCase().contains('short english') &&
          !candidate.toLowerCase().contains('comma-separated') &&
          !candidate.toLowerCase().contains('apple, pencil')) {
        return candidate;
      }
    }

    // Pass 3: extract concrete nouns that follow articles — likely real objects.
    final articleNounPattern = RegExp(r'\b(?:a|an|the)\s+([a-z][a-z\s]{1,25}?)(?=[,.\s]|$)');
    final nouns = articleNounPattern
        .allMatches(text.toLowerCase())
        .map((m) => m.group(1)!.trim())
        .where((n) => n.isNotEmpty && n.split(' ').length <= 3)
        .where((n) => !_promptWords.contains(n))
        .toSet()
        .take(8)
        .toList();
    return nouns.join(', ');
  }

  // Words from the vision prompt itself — must never appear as "objects".
  static const _promptWords = {
    'comma', 'comma-separated', 'list', 'object', 'objects', 'image',
    'distinct', 'short', 'english', 'name', 'example', 'following',
    'photo', 'picture', 'figure', 'apple', 'pencil', 'water bottle',
    'notebook', 'reply', 'answer', 'each', 'every',
  };
}
