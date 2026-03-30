import 'dart:async';
import 'dart:convert';
import 'dart:developer' as dev;

import 'package:dio/dio.dart';
import 'package:seedsower_ai/core/constants/app_constants.dart';
import 'package:seedsower_ai/core/error/failures.dart';

/// Immutable configuration for a single OpenAI-compatible cloud LLM provider.
class CloudLlmProvider {
  const CloudLlmProvider({
    required this.name,
    required this.baseUrl,
    required this.apiKey,
    required this.model,
    this.extraHeaders = const {},
  });

  /// Human-readable name (e.g. "gemini", "groq", "openrouter").
  final String name;

  /// OpenAI-compatible chat/completions endpoint URL.
  final String baseUrl;

  /// API key for authentication.
  final String apiKey;

  /// Model identifier to use (e.g. "gemini-2.5-flash-lite").
  final String model;

  /// Extra headers required by this provider (e.g. HTTP-Referer for OpenRouter).
  final Map<String, String> extraHeaders;
}

/// Multi-provider cloud LLM service using OpenAI-compatible SSE streaming.
///
/// Tries providers in order; on HTTP 429 (rate limit) skips to the next
/// provider. Throws [AllProvidersExhausted] if all providers fail.
class CloudLlmService {
  CloudLlmService({
    required Dio dio,
    required List<CloudLlmProvider> providers,
  })  : _dio = dio,
        _providers = List.unmodifiable(providers);

  final Dio _dio;
  final List<CloudLlmProvider> _providers;

  /// The configured providers (read-only).
  List<CloudLlmProvider> get providers => _providers;

  /// Streams tokens from cloud LLM using the first available provider.
  ///
  /// [messages] should follow OpenAI chat format:
  /// `[{"role": "system", "content": "..."}, {"role": "user", "content": "..."}]`
  ///
  /// Tries providers in priority order. On 429 or network failure, moves to
  /// the next provider. On 401/403, logs a warning and skips.
  ///
  /// **Timeout behavior:** With `ResponseType.stream`, Dio's `receiveTimeout`
  /// applies only to the **first byte** of the response, not the total stream
  /// duration. Once the first byte arrives, the stream can run indefinitely.
  /// This means a slow LLM generating tokens over 90+ seconds will NOT be
  /// timed out — which is the desired behavior for streaming responses.
  /// See [AppConstants.cloudReceiveTimeout] for the configured value (90s).
  ///
  /// Throws [AllProvidersExhausted] if no provider can serve the request.
  Stream<String> chatStream(
    List<Map<String, String>> messages, {
    double temperature = AppConstants.slmDefaultTemperature,
    int maxTokens = AppConstants.cloudMaxTokens,
  }) async* {
    Object? lastError;

    for (final provider in _providers) {
      try {
        await for (final token in _streamFromProvider(
          provider,
          messages,
          temperature: temperature,
          maxTokens: maxTokens,
        )) {
          yield token;
        }
        return; // success — stop trying other providers
      } on ApiRateLimited {
        dev.log(
          '[Cloud] ${provider.name} rate limited, trying next...',
          name: 'seedsower.cloud',
        );
        lastError = const ApiRateLimited();
        continue;
      } on ApiAuthFailed {
        dev.log(
          '[Cloud] ${provider.name} auth failed, skipping',
          name: 'seedsower.cloud',
        );
        lastError = ApiAuthFailed(providerName: provider.name);
        continue;
      } on DioException catch (e) {
        dev.log(
          '[Cloud] ${provider.name} network error: ${e.message}',
          name: 'seedsower.cloud',
        );
        lastError = e;
        continue;
      }
    }

    // All providers failed
    dev.log(
      '[Cloud] All providers exhausted (last error: $lastError)',
      name: 'seedsower.cloud',
    );
    throw const AllProvidersExhausted();
  }

  /// Sends a streaming request to a single provider and yields tokens.
  Stream<String> _streamFromProvider(
    CloudLlmProvider provider,
    List<Map<String, String>> messages, {
    required double temperature,
    required int maxTokens,
  }) async* {
    final response = await _dio.post<ResponseBody>(
      provider.baseUrl,
      options: Options(
        headers: {
          'Authorization': 'Bearer ${provider.apiKey}',
          'Content-Type': 'application/json',
          ...provider.extraHeaders,
        },
        responseType: ResponseType.stream,
        sendTimeout: AppConstants.cloudConnectTimeout,
        receiveTimeout: AppConstants.cloudReceiveTimeout,
        // Accept all status codes so our code handles 429/401/404 instead of
        // Dio throwing a DioException before we can inspect the status.
        validateStatus: (status) => true,
      ),
      data: {
        'model': provider.model,
        'messages': messages,
        'temperature': temperature,
        'max_tokens': maxTokens,
        'stream': true,
      },
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode == 429) {
      throw const ApiRateLimited();
    }
    if (statusCode == 401 || statusCode == 403) {
      throw ApiAuthFailed(providerName: provider.name);
    }
    if (statusCode < 200 || statusCode >= 300) {
      dev.log(
        '[Cloud] ${provider.name} HTTP $statusCode',
        name: 'seedsower.cloud',
      );
      throw DioException(
        requestOptions: response.requestOptions,
        message: '${provider.name} returned HTTP $statusCode',
      );
    }

    final stream = response.data?.stream;
    if (stream == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'No response stream from ${provider.name}',
      );
    }

    yield* _parseSSEStream(stream, provider.name);
  }

  /// Parses an SSE byte stream into individual content tokens.
  ///
  /// Handles the standard OpenAI streaming format:
  /// ```
  /// data: {"choices":[{"delta":{"content":"Hello"}}]}
  /// data: [DONE]
  /// ```
  Stream<String> _parseSSEStream(
    Stream<List<int>> byteStream,
    String providerName,
  ) async* {
    final buffer = StringBuffer();

    // Use Utf8Decoder as a stream transformer so that multi-byte UTF-8
    // sequences (e.g. Vietnamese diacritics) split across HTTP chunks are
    // buffered and decoded correctly instead of producing U+FFFD.
    // Cast needed because Dio's stream is Stream<Uint8List> but Utf8Decoder
    // expects StreamTransformer<List<int>, String>.
    await for (final textChunk in byteStream
        .cast<List<int>>()
        .transform(const Utf8Decoder(allowMalformed: true))) {
      buffer.write(textChunk);

      // Process complete lines from the buffer
      final content = buffer.toString();
      final lines = content.split('\n');

      // Keep the last incomplete line in the buffer
      buffer
        ..clear()
        ..write(lines.last);

      for (var i = 0; i < lines.length - 1; i++) {
        final line = lines[i].trim();
        if (line.isEmpty) continue;

        if (line == 'data: [DONE]') {
          return;
        }

        if (!line.startsWith('data: ')) continue;

        final jsonStr = line.substring(6); // strip "data: "
        try {
          final json = jsonDecode(jsonStr) as Map<String, dynamic>;

          // Handle streaming error responses
          if (json.containsKey('error')) {
            final error = json['error'] as Map<String, dynamic>?;
            final code = error?['code']?.toString() ?? '';
            if (code == '429' || code == 'rate_limit_exceeded') {
              throw const ApiRateLimited();
            }
            dev.log(
              '[Cloud] $providerName SSE error: $error',
              name: 'seedsower.cloud',
            );
            continue;
          }

          final choices = json['choices'] as List<dynamic>?;
          if (choices == null || choices.isEmpty) continue;

          final delta =
              (choices[0] as Map<String, dynamic>)['delta'] as Map<String, dynamic>?;
          final token = delta?['content'] as String?;
          if (token != null && token.isNotEmpty) {
            yield token;
          }
        } on FormatException {
          // Skip malformed JSON lines
          dev.log(
            '[Cloud] $providerName malformed SSE line: $jsonStr',
            name: 'seedsower.cloud',
          );
        }
      }
    }
  }
}
