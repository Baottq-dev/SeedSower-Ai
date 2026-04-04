import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/cloud_llm_service.dart';

// -- Mocks --

class MockDio extends Mock implements Dio {}

class FakeOptions extends Fake implements Options {}

class FakeRequestOptions extends Fake implements RequestOptions {}

void main() {
  late MockDio mockDio;

  const testProvider = CloudLlmProvider(
    name: 'test-provider',
    baseUrl: 'https://api.test.com/v1/chat/completions',
    apiKey: 'test-key',
    model: 'test-model',
  );

  const testProvider2 = CloudLlmProvider(
    name: 'test-provider-2',
    baseUrl: 'https://api.test2.com/v1/chat/completions',
    apiKey: 'test-key-2',
    model: 'test-model-2',
  );

  final testMessages = [
    {'role': 'system', 'content': 'You are helpful.'},
    {'role': 'user', 'content': 'Hello'},
  ];

  setUpAll(() {
    registerFallbackValue(FakeOptions());
    registerFallbackValue(FakeRequestOptions());
  });

  setUp(() {
    mockDio = MockDio();
  });

  /// Creates SSE-formatted bytes for a list of tokens.
  List<int> sseBytes(List<String> tokens, {bool includeDone = true}) {
    final buffer = StringBuffer();
    for (final token in tokens) {
      final json = jsonEncode({
        'choices': [
          {
            'delta': {'content': token},
          }
        ],
      });
      buffer.writeln('data: $json');
      buffer.writeln();
    }
    if (includeDone) {
      buffer.writeln('data: [DONE]');
      buffer.writeln();
    }
    return utf8.encode(buffer.toString());
  }

  /// Sets up mockDio to return a streaming response with the given bytes.
  void stubStreamResponse(
    String url, {
    required List<int> bytes,
    int statusCode = 200,
  }) {
    final stream = Stream.value(Uint8List.fromList(bytes));
    final responseBody = ResponseBody(stream, statusCode);
    when(() => mockDio.post<ResponseBody>(
          any(),
          options: any(named: 'options'),
          data: any(named: 'data'),
        )).thenAnswer((_) async => Response<ResponseBody>(
          requestOptions: RequestOptions(path: url),
          data: responseBody,
          statusCode: statusCode,
        ));
  }

  /// Sets up mockDio to return a 429 response.
  void stubRateLimited(String url) {
    final stream = Stream<Uint8List>.value(Uint8List.fromList(utf8.encode('')));
    final responseBody = ResponseBody(stream, 429);
    when(() => mockDio.post<ResponseBody>(
          any(),
          options: any(named: 'options'),
          data: any(named: 'data'),
        )).thenAnswer((_) async => Response<ResponseBody>(
          requestOptions: RequestOptions(path: url),
          data: responseBody,
          statusCode: 429,
        ));
  }

  // ------------------------------------------------------------------
  // SSE parsing
  // ------------------------------------------------------------------

  group('SSE parsing', () {
    test('parses tokens from valid SSE stream', () async {
      final service = CloudLlmService(
        dio: mockDio,
        providers: [testProvider],
      );

      stubStreamResponse(
        testProvider.baseUrl,
        bytes: sseBytes(['Hello', ' world', '!']),
      );

      final tokens = await service.chatStream(testMessages).toList();

      expect(tokens, ['Hello', ' world', '!']);
    });

    test('ignores empty SSE lines', () async {
      final service = CloudLlmService(
        dio: mockDio,
        providers: [testProvider],
      );

      final bytes = utf8.encode(
        '\n\ndata: ${jsonEncode({
              'choices': [
                {
                  'delta': {'content': 'token'}
                }
              ]
            })}\n\ndata: [DONE]\n\n',
      );

      stubStreamResponse(testProvider.baseUrl, bytes: bytes);

      final tokens = await service.chatStream(testMessages).toList();
      expect(tokens, ['token']);
    });

    test('skips malformed JSON lines gracefully', () async {
      final service = CloudLlmService(
        dio: mockDio,
        providers: [testProvider],
      );

      final validJson = jsonEncode({
        'choices': [
          {
            'delta': {'content': 'ok'}
          }
        ],
      });

      final bytes = utf8.encode(
        'data: {invalid json}\ndata: $validJson\ndata: [DONE]\n',
      );

      stubStreamResponse(testProvider.baseUrl, bytes: bytes);

      final tokens = await service.chatStream(testMessages).toList();
      expect(tokens, ['ok']);
    });
  });

  // ------------------------------------------------------------------
  // Provider rotation
  // ------------------------------------------------------------------

  group('provider rotation', () {
    test('tries next provider when first returns 429', () async {
      // First provider returns 429, second succeeds
      var callCount = 0;
      when(() => mockDio.post<ResponseBody>(
            any(),
            options: any(named: 'options'),
            data: any(named: 'data'),
          )).thenAnswer((invocation) async {
        callCount++;
        if (callCount == 1) {
          // First call → 429
          final stream = Stream<Uint8List>.value(Uint8List.fromList(utf8.encode('')));
          return Response<ResponseBody>(
            requestOptions: RequestOptions(path: testProvider.baseUrl),
            data: ResponseBody(stream, 429),
            statusCode: 429,
          );
        }
        // Second call → success
        final stream = Stream.value(Uint8List.fromList(sseBytes(['Hi'])));
        return Response<ResponseBody>(
          requestOptions: RequestOptions(path: testProvider2.baseUrl),
          data: ResponseBody(stream, 200),
          statusCode: 200,
        );
      });

      final service = CloudLlmService(
        dio: mockDio,
        providers: [testProvider, testProvider2],
      );

      final tokens = await service.chatStream(testMessages).toList();

      expect(tokens, ['Hi']);
      expect(callCount, 2);
    });

    test('throws AllProvidersExhausted when all return 429', () async {
      stubRateLimited(testProvider.baseUrl);

      final service = CloudLlmService(
        dio: mockDio,
        providers: [testProvider],
      );

      await expectLater(
        () async => service.chatStream(testMessages).toList(),
        throwsA(isA<AllProvidersExhausted>()),
      );
    });

    test('skips provider on auth failure (401) and tries next', () async {
      var callCount = 0;
      when(() => mockDio.post<ResponseBody>(
            any(),
            options: any(named: 'options'),
            data: any(named: 'data'),
          )).thenAnswer((invocation) async {
        callCount++;
        if (callCount == 1) {
          // First call → 401
          final stream = Stream<Uint8List>.value(Uint8List.fromList(utf8.encode('')));
          return Response<ResponseBody>(
            requestOptions: RequestOptions(path: testProvider.baseUrl),
            data: ResponseBody(stream, 401),
            statusCode: 401,
          );
        }
        // Second call → success
        final stream = Stream.value(Uint8List.fromList(sseBytes(['OK'])));
        return Response<ResponseBody>(
          requestOptions: RequestOptions(path: testProvider2.baseUrl),
          data: ResponseBody(stream, 200),
          statusCode: 200,
        );
      });

      final service = CloudLlmService(
        dio: mockDio,
        providers: [testProvider, testProvider2],
      );

      final tokens = await service.chatStream(testMessages).toList();

      expect(tokens, ['OK']);
      expect(callCount, 2);
    });

    test('skips provider on network error and tries next', () async {
      var callCount = 0;
      when(() => mockDio.post<ResponseBody>(
            any(),
            options: any(named: 'options'),
            data: any(named: 'data'),
          )).thenAnswer((invocation) async {
        callCount++;
        if (callCount == 1) {
          throw DioException(
            requestOptions: RequestOptions(path: testProvider.baseUrl),
            type: DioExceptionType.connectionTimeout,
          );
        }
        final stream = Stream.value(Uint8List.fromList(sseBytes(['Fallback'])));
        return Response<ResponseBody>(
          requestOptions: RequestOptions(path: testProvider2.baseUrl),
          data: ResponseBody(stream, 200),
          statusCode: 200,
        );
      });

      final service = CloudLlmService(
        dio: mockDio,
        providers: [testProvider, testProvider2],
      );

      final tokens = await service.chatStream(testMessages).toList();

      expect(tokens, ['Fallback']);
    });
  });

  // ------------------------------------------------------------------
  // providers list
  // ------------------------------------------------------------------

  group('providers', () {
    test('exposes read-only providers list', () {
      final service = CloudLlmService(
        dio: mockDio,
        providers: [testProvider, testProvider2],
      );

      expect(service.providers, hasLength(2));
      expect(service.providers.first.name, 'test-provider');
    });
  });
}
