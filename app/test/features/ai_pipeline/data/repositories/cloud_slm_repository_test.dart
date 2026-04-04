import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/repositories/cloud_slm_repository.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/cloud_llm_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/slm_state.dart';

// -- Mocks --

class MockCloudLlmService extends Mock implements CloudLlmService {}

void main() {
  late MockCloudLlmService mockService;
  late CloudSlmRepository repo;

  setUp(() {
    mockService = MockCloudLlmService();
    repo = CloudSlmRepository(cloudLlmService: mockService);
  });

  tearDown(() async {
    await repo.dispose();
  });

  // ------------------------------------------------------------------
  // loadModel
  // ------------------------------------------------------------------

  group('loadModel', () {
    test('sets state to SlmReady immediately (no-op)', () async {
      await repo.loadModel();

      expect(repo.state, isA<SlmReady>());
    });

    test('emits SlmReady on stateStream', () async {
      final states = <SlmState>[];
      repo.stateStream.listen(states.add);

      await repo.loadModel();
      await Future<void>.delayed(Duration.zero);

      expect(states, [isA<SlmReady>()]);
    });
  });

  // ------------------------------------------------------------------
  // unloadModel
  // ------------------------------------------------------------------

  group('unloadModel', () {
    test('sets state to SlmNotLoaded', () async {
      await repo.loadModel();
      await repo.unloadModel();

      expect(repo.state, isA<SlmNotLoaded>());
    });
  });

  // ------------------------------------------------------------------
  // chat
  // ------------------------------------------------------------------

  group('chat', () {
    test('streams tokens from CloudLlmService', () async {
      when(() => mockService.chatStream(
            any(),
            temperature: any(named: 'temperature'),
            maxTokens: any(named: 'maxTokens'),
          )).thenAnswer((_) => Stream.fromIterable(['Hello', ' world']));

      await repo.loadModel();

      final tokens = await repo.chat('Hi').toList();

      expect(tokens, ['Hello', ' world']);
      expect(repo.state, isA<SlmReady>());
    });

    test('transitions through SlmGenerating during chat', () async {
      when(() => mockService.chatStream(
            any(),
            temperature: any(named: 'temperature'),
            maxTokens: any(named: 'maxTokens'),
          )).thenAnswer((_) => Stream.fromIterable(['a', 'b']));

      await repo.loadModel();

      final states = <SlmState>[];
      repo.stateStream.listen(states.add);

      await repo.chat('Hi').toList();
      await Future<void>.delayed(Duration.zero);

      // Should see: SlmGenerating(0), SlmGenerating(1), SlmGenerating(2), SlmReady
      expect(states.where((s) => s is SlmGenerating).length, 3);
      expect(states.last, isA<SlmReady>());
    });

    test('removes failed user message from history on error', () async {
      var callCount = 0;
      when(() => mockService.chatStream(
            any(),
            temperature: any(named: 'temperature'),
            maxTokens: any(named: 'maxTokens'),
          )).thenAnswer((_) {
        callCount++;
        if (callCount == 1) {
          return Stream.error(const AllProvidersExhausted());
        }
        return Stream.fromIterable(['OK']);
      });

      await repo.loadModel();

      // First chat fails
      await expectLater(
        () async => repo.chat('fail').toList(),
        throwsA(isA<AllProvidersExhausted>()),
      );

      // Second chat succeeds — history should be clean
      final tokens = await repo.chat('succeed').toList();
      expect(tokens, ['OK']);
    });
  });

  // ------------------------------------------------------------------
  // generateResponse
  // ------------------------------------------------------------------

  group('generateResponse', () {
    test('streams tokens without maintaining history', () async {
      when(() => mockService.chatStream(
            any(),
            temperature: any(named: 'temperature'),
            maxTokens: any(named: 'maxTokens'),
          )).thenAnswer((_) => Stream.fromIterable(['response']));

      await repo.loadModel();

      final tokens = await repo.generateResponse('prompt').toList();

      expect(tokens, ['response']);
    });
  });

  // ------------------------------------------------------------------
  // resetChat
  // ------------------------------------------------------------------

  group('resetChat', () {
    test('clears history without changing state', () async {
      when(() => mockService.chatStream(
            any(),
            temperature: any(named: 'temperature'),
            maxTokens: any(named: 'maxTokens'),
          )).thenAnswer((_) => Stream.fromIterable(['Hi']));

      await repo.loadModel();
      await repo.chat('Hello').toList();

      repo.resetChat();

      // State should remain SlmReady
      expect(repo.state, isA<SlmReady>());
    });
  });

  // ------------------------------------------------------------------
  // dispose
  // ------------------------------------------------------------------

  group('dispose', () {
    test('sets state to SlmNotLoaded', () async {
      await repo.loadModel();
      expect(repo.state, isA<SlmReady>());

      await repo.dispose();
      expect(repo.state, isA<SlmNotLoaded>());
    });

    test('does not throw when setState called after dispose', () async {
      await repo.loadModel();
      await repo.dispose();

      // Calling loadModel after dispose should not crash
      // (isClosed guard on StreamController)
      await repo.loadModel();
      expect(repo.state, isA<SlmReady>());
    });
  });

  // ------------------------------------------------------------------
  // history management
  // ------------------------------------------------------------------

  group('history management', () {
    test('accumulates history across chat calls', () async {
      var callCount = 0;
      when(() => mockService.chatStream(
            any(),
            temperature: any(named: 'temperature'),
            maxTokens: any(named: 'maxTokens'),
          )).thenAnswer((invocation) {
        callCount++;
        final messages =
            invocation.positionalArguments[0] as List<Map<String, String>>;
        // First call: system + user = 2 messages
        // Second call: system + user + assistant + user = 4 messages
        if (callCount == 1) {
          expect(messages.length, 2); // system + user
        } else {
          expect(messages.length, 4); // system + user + assistant + user
        }
        return Stream.fromIterable(['reply$callCount']);
      });

      await repo.loadModel();

      await repo.chat('msg1').toList();
      await repo.chat('msg2').toList();
    });

    test('sends fresh messages after resetChat', () async {
      var callCount = 0;
      when(() => mockService.chatStream(
            any(),
            temperature: any(named: 'temperature'),
            maxTokens: any(named: 'maxTokens'),
          )).thenAnswer((invocation) {
        callCount++;
        final messages =
            invocation.positionalArguments[0] as List<Map<String, String>>;
        // After reset, should have system + user = 2 messages
        if (callCount == 2) {
          expect(messages.length, 2);
        }
        return Stream.fromIterable(['r']);
      });

      await repo.loadModel();
      await repo.chat('first').toList();
      repo.resetChat();
      await repo.chat('fresh start').toList();
    });
  });
}
