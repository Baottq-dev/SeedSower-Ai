import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/kokoro_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/tts_state.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

class MockOfflineTts extends Mock implements sherpa.OfflineTts {}

void main() {
  late MockOfflineTts mockTts;
  late KokoroService service;

  setUp(() {
    mockTts = MockOfflineTts();
  });

  group('initial state', () {
    test('state is TtsNotLoaded when no injected TTS', () {
      service = KokoroService();
      expect(service.state, isA<TtsNotLoaded>());
    });
  });

  group('loadModel (with injected tts)', () {
    test('transitions to TtsReady on success', () async {
      service = KokoroService(tts: mockTts);

      final states = <TtsState>[];
      service.stateStream.listen(states.add);

      await service.loadModel(
        modelPath: '/data/tts/model.int8.onnx',
        voicesPath: '/data/tts/voices.bin',
        tokensPath: '/data/tts/tokens.txt',
        dataDirPath: '/data/tts/espeak-ng-data',
      );

      await Future<void>.delayed(Duration.zero);
      expect(service.state, isA<TtsReady>());
      expect(states.last, isA<TtsReady>());
    });

    test('emits TtsLoading before TtsReady', () async {
      service = KokoroService(tts: mockTts);

      final states = <TtsState>[];
      service.stateStream.listen(states.add);

      await service.loadModel(
        modelPath: '/data/tts/model.int8.onnx',
        voicesPath: '/data/tts/voices.bin',
        tokensPath: '/data/tts/tokens.txt',
        dataDirPath: '/data/tts/espeak-ng-data',
      );

      await Future<void>.delayed(Duration.zero);
      expect(states, [isA<TtsLoading>(), isA<TtsReady>()]);
    });
  });

  group('synthesize', () {
    setUp(() async {
      service = KokoroService(tts: mockTts);
      await service.loadModel(
        modelPath: '/data/tts/model.int8.onnx',
        voicesPath: '/data/tts/voices.bin',
        tokensPath: '/data/tts/tokens.txt',
        dataDirPath: '/data/tts/espeak-ng-data',
      );
    });

    test('throws StateError when model not loaded', () {
      final unloaded = KokoroService();
      expect(
        () => unloaded.synthesize('Hello'),
        throwsA(isA<StateError>()),
      );
    });

    test('returns samples from OfflineTts.generate', () {
      final fakeSamples = Float32List.fromList([0.1, 0.2, 0.3]);
      when(() => mockTts.generate(text: any(named: 'text'), sid: any(named: 'sid'), speed: any(named: 'speed')))
          .thenReturn(sherpa.GeneratedAudio(samples: fakeSamples, sampleRate: 24000));

      final (samples, sampleRate) = service.synthesize('Hello world');

      expect(samples, fakeSamples);
      expect(sampleRate, 24000);
    });

    test('passes speakerId and speed to generate', () {
      when(() => mockTts.generate(
            text: any(named: 'text'),
            sid: any(named: 'sid'),
            speed: any(named: 'speed'),
          )).thenReturn(
        sherpa.GeneratedAudio(samples: Float32List(0), sampleRate: 24000),
      );

      service.synthesize('Hi', speakerId: 3, speed: 1.5);

      verify(() => mockTts.generate(text: 'Hi', sid: 3, speed: 1.5)).called(1);
    });

    test('state transitions to TtsSynthesizing then TtsReady', () async {
      final states = <TtsState>[];
      service.stateStream.listen(states.add);

      when(() => mockTts.generate(
            text: any(named: 'text'),
            sid: any(named: 'sid'),
            speed: any(named: 'speed'),
          )).thenReturn(
        sherpa.GeneratedAudio(samples: Float32List(0), sampleRate: 24000),
      );

      service.synthesize('Test');
      await Future<void>.delayed(Duration.zero);

      expect(states, [isA<TtsSynthesizing>(), isA<TtsReady>()]);
    });
  });

  group('numSpeakers and sampleRate', () {
    test('returns 0 when model not loaded', () {
      service = KokoroService();
      expect(service.numSpeakers, 0);
      expect(service.sampleRate, 0);
    });

    test('delegates to OfflineTts when loaded', () async {
      service = KokoroService(tts: mockTts);
      await service.loadModel(
        modelPath: '/data/tts/model.int8.onnx',
        voicesPath: '/data/tts/voices.bin',
        tokensPath: '/data/tts/tokens.txt',
        dataDirPath: '/data/tts/espeak-ng-data',
      );

      when(() => mockTts.numSpeakers).thenReturn(11);
      when(() => mockTts.sampleRate).thenReturn(24000);

      expect(service.numSpeakers, 11);
      expect(service.sampleRate, 24000);
    });
  });

  group('unloadModel', () {
    test('calls free and sets state to TtsNotLoaded', () async {
      service = KokoroService(tts: mockTts);
      await service.loadModel(
        modelPath: '/data/tts/model.int8.onnx',
        voicesPath: '/data/tts/voices.bin',
        tokensPath: '/data/tts/tokens.txt',
        dataDirPath: '/data/tts/espeak-ng-data',
      );

      when(() => mockTts.free()).thenReturn(null);
      await service.unloadModel();

      verify(() => mockTts.free()).called(1);
      expect(service.state, isA<TtsNotLoaded>());
    });
  });

  group('dispose', () {
    test('frees tts and closes stream', () async {
      service = KokoroService(tts: mockTts);
      await service.loadModel(
        modelPath: '/data/tts/model.int8.onnx',
        voicesPath: '/data/tts/voices.bin',
        tokensPath: '/data/tts/tokens.txt',
        dataDirPath: '/data/tts/espeak-ng-data',
      );

      when(() => mockTts.free()).thenReturn(null);
      await service.dispose();

      expect(service.state, isA<TtsNotLoaded>());
    });
  });
}
