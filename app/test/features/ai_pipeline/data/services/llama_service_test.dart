import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:llamadart/llamadart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/llama_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/slm_state.dart';

// -- Mocks --

class MockLlamaEngine extends Mock implements LlamaEngine {}

// -- Helpers --

void _setUpFallbackValues() {
  registerFallbackValue(const ModelParams());
  registerFallbackValue(const GenerationParams());
  registerFallbackValue(const LlamaTextContent(''));
  registerFallbackValue(<LlamaChatMessage>[]);
}

/// Creates a single [LlamaCompletionChunk] carrying [content] text.
LlamaCompletionChunk _chunk(String content, {String? thinking}) {
  return LlamaCompletionChunk(
    id: 'test',
    object: 'chat.completion.chunk',
    created: 0,
    model: 'test-model',
    choices: [
      LlamaCompletionChunkChoice(
        index: 0,
        delta: LlamaCompletionChunkDelta(
          content: content,
          thinking: thinking,
        ),
      ),
    ],
  );
}

void main() {
  _setUpFallbackValues();

  late MockLlamaEngine mockEngine;
  late LlamaService service;

  setUp(() {
    mockEngine = MockLlamaEngine();
    service = LlamaService(engine: mockEngine);
  });

  tearDown(() async {
    // Avoid disposing a real engine — just close stream controller.
    // Service's dispose calls engine.dispose(), so we stub it.
    when(() => mockEngine.dispose()).thenAnswer((_) async {});
    when(() => mockEngine.unloadModel()).thenAnswer((_) async {});
    await service.dispose();
  });

  // ------------------------------------------------------------------
  // State
  // ------------------------------------------------------------------

  group('initial state', () {
    test('state is SlmNotLoaded', () {
      expect(service.state, isA<SlmNotLoaded>());
    });
  });

  // ------------------------------------------------------------------
  // loadModel
  // ------------------------------------------------------------------

  group('loadModel', () {
    test('transitions to SlmLoading then SlmReady on success', () async {
      when(() => mockEngine.loadModel(
            any(),
            modelParams: any(named: 'modelParams'),
          )).thenAnswer((_) async {});
      when(() => mockEngine.isReady).thenReturn(true);

      final states = <SlmState>[];
      service.stateStream.listen(states.add);

      await service.loadModel('/path/to/model.gguf');
      // Let microtask queue flush so broadcast stream delivers all events.
      await Future<void>.delayed(Duration.zero);

      expect(states, [isA<SlmLoading>(), isA<SlmReady>()]);
      expect(service.state, isA<SlmReady>());
    });

    test('transitions to SlmError on LlamaModelException', () async {
      when(() => mockEngine.loadModel(
            any(),
            modelParams: any(named: 'modelParams'),
          )).thenThrow(LlamaModelException('load failed'));

      expect(
        () => service.loadModel('/bad/path.gguf'),
        throwsA(isA<LlamaModelException>()),
      );

      // Let microtask queue flush
      await Future<void>.delayed(Duration.zero);
      expect(service.state, isA<SlmError>());
      final error = service.state as SlmError;
      expect(error.failure, isA<SlmFailed>());
    });

    test('passes tier config to ModelParams', () async {
      when(() => mockEngine.loadModel(
            any(),
            modelParams: any(named: 'modelParams'),
          )).thenAnswer((_) async {});

      await service.loadModel(
        '/model.gguf',
        contextSize: 8192,
        batchSize: 256,
      );

      final captured = verify(
        () => mockEngine.loadModel(
          any(),
          modelParams: captureAny(named: 'modelParams'),
        ),
      ).captured.single as ModelParams;

      expect(captured.contextSize, 8192);
      expect(captured.gpuLayers, 0);
      expect(captured.batchSize, 256);
    });
  });

  // ------------------------------------------------------------------
  // unloadModel
  // ------------------------------------------------------------------

  group('unloadModel', () {
    test('transitions to SlmNotLoaded', () async {
      when(() => mockEngine.unloadModel()).thenAnswer((_) async {});

      await service.unloadModel();
      expect(service.state, isA<SlmNotLoaded>());
    });
  });

  // ------------------------------------------------------------------
  // generateStream
  // ------------------------------------------------------------------

  group('generateStream', () {
    setUp(() {
      when(() => mockEngine.isReady).thenReturn(true);
    });

    test('emits tokens and updates state', () async {
      when(() => mockEngine.create(
            any(),
            params: any(named: 'params'),
            enableThinking: any(named: 'enableThinking'),
          )).thenAnswer(
        (_) => Stream.fromIterable([
          _chunk('Hello'),
          _chunk(' world'),
        ]),
      );

      final tokens = <String>[];
      await for (final t
          in service.generateStream('Hi', systemPrompt: 'Be helpful')) {
        tokens.add(t);
      }

      expect(tokens, ['Hello', ' world']);
      expect(service.state, isA<SlmReady>());
    });

    test('throws LlamaStateException when model not loaded', () {
      when(() => mockEngine.isReady).thenReturn(false);

      expect(
        () => service.generateStream('Hi').toList(),
        throwsA(isA<LlamaStateException>()),
      );
    });

    test('sets SlmError on generation failure', () async {
      when(() => mockEngine.create(
            any(),
            params: any(named: 'params'),
            enableThinking: any(named: 'enableThinking'),
          )).thenAnswer(
        (_) => Stream.error(LlamaInferenceException('oom')),
      );

      expect(
        () => service.generateStream('Hi').toList(),
        throwsA(isA<LlamaInferenceException>()),
      );

      await Future<void>.delayed(Duration.zero);
      expect(service.state, isA<SlmError>());
    });
  });

  // ------------------------------------------------------------------
  // chat
  // ------------------------------------------------------------------

  group('chat', () {
    setUp(() {
      when(() => mockEngine.isReady).thenReturn(true);
      // Stub ChatSession dependencies
      when(() => mockEngine.getContextSize()).thenAnswer((_) async => 4096);
      when(() => mockEngine.chatTemplate(any()))
          .thenAnswer((_) async => const LlamaChatTemplateResult(prompt: '', tokenCount: 10));
    });

    test('emits tokens via ChatSession', () async {
      when(() => mockEngine.create(
            any(),
            params: any(named: 'params'),
            tools: any(named: 'tools'),
            toolChoice: any(named: 'toolChoice'),
            parallelToolCalls: any(named: 'parallelToolCalls'),
            enableThinking: any(named: 'enableThinking'),
            chatTemplateKwargs: any(named: 'chatTemplateKwargs'),
          )).thenAnswer(
        (_) => Stream.fromIterable([
          _chunk('Xin'),
          _chunk(' chào'),
        ]),
      );

      final tokens = <String>[];
      await for (final t in service.chat('Hello', systemPrompt: 'Be friendly')) {
        tokens.add(t);
      }

      expect(tokens, ['Xin', ' chào']);
      expect(service.state, isA<SlmReady>());
    });

    test('accumulates history across multiple calls', () async {
      when(() => mockEngine.create(
            any(),
            params: any(named: 'params'),
            tools: any(named: 'tools'),
            toolChoice: any(named: 'toolChoice'),
            parallelToolCalls: any(named: 'parallelToolCalls'),
            enableThinking: any(named: 'enableThinking'),
            chatTemplateKwargs: any(named: 'chatTemplateKwargs'),
          )).thenAnswer(
        (_) => Stream.fromIterable([_chunk('response')]),
      );

      // First message creates session
      await service.chat('msg1').toList();
      // Second message reuses session
      await service.chat('msg2').toList();

      // engine.create should have been called twice
      verify(() => mockEngine.create(
            any(),
            params: any(named: 'params'),
            tools: any(named: 'tools'),
            toolChoice: any(named: 'toolChoice'),
            parallelToolCalls: any(named: 'parallelToolCalls'),
            enableThinking: any(named: 'enableThinking'),
            chatTemplateKwargs: any(named: 'chatTemplateKwargs'),
          )).called(2);
    });
  });

  // ------------------------------------------------------------------
  // resetChatHistory
  // ------------------------------------------------------------------

  group('resetChatHistory', () {
    test('does not throw when no session exists', () {
      expect(() => service.resetChatHistory(), returnsNormally);
    });
  });

  // ------------------------------------------------------------------
  // stripThinkingBlocks
  // ------------------------------------------------------------------

  group('stripThinkingBlocks', () {
    test('removes single think block', () {
      const input = '<think>reasoning here</think>The answer is 42.';
      expect(LlamaService.stripThinkingBlocks(input), 'The answer is 42.');
    });

    test('removes multiline think block', () {
      const input = '<think>\nstep 1\nstep 2\n</think>\nHello!';
      expect(LlamaService.stripThinkingBlocks(input), 'Hello!');
    });

    test('removes multiple think blocks', () {
      const input = '<think>a</think>Hi<think>b</think> there';
      expect(LlamaService.stripThinkingBlocks(input), 'Hi there');
    });

    test('returns unchanged text without think blocks', () {
      const input = 'Just normal text';
      expect(LlamaService.stripThinkingBlocks(input), input);
    });

    test('handles empty string', () {
      expect(LlamaService.stripThinkingBlocks(''), '');
    });
  });

  // ------------------------------------------------------------------
  // dispose
  // ------------------------------------------------------------------

  group('dispose', () {
    test('calls engine.dispose and sets state to NotLoaded', () async {
      when(() => mockEngine.dispose()).thenAnswer((_) async {});

      await service.dispose();
      expect(service.state, isA<SlmNotLoaded>());
    });
  });
}
