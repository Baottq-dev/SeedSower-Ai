import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/model_manager.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/pipeline_phase.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/slm_state.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/stt_state.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/tts_state.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/slm_repository.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/stt_repository.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/tts_repository.dart';

// Mocks
class MockSttRepository extends Mock implements SttRepository {}

class MockSlmRepository extends Mock implements SlmRepository {}

class MockTtsRepository extends Mock implements TtsRepository {}

void main() {
  late MockSttRepository mockStt;
  late MockSlmRepository mockSlm;
  late MockTtsRepository mockTts;
  late ModelManager manager;

  setUp(() {
    mockStt = MockSttRepository();
    mockSlm = MockSlmRepository();
    mockTts = MockTtsRepository();

    // Default stubs: all loads/unloads succeed instantly.
    when(() => mockStt.loadModel()).thenAnswer((_) async {});
    when(() => mockStt.unloadModel()).thenAnswer((_) async {});
    when(() => mockSlm.loadModel()).thenAnswer((_) async {});
    when(() => mockSlm.unloadModel()).thenAnswer((_) async {});
    when(() => mockTts.loadModel()).thenAnswer((_) async {});
    when(() => mockTts.unloadModel()).thenAnswer((_) async {});

    // Default state stubs.
    when(() => mockStt.state).thenReturn(const SttNotLoaded());
    when(() => mockSlm.state).thenReturn(const SlmNotLoaded());
    when(() => mockTts.state).thenReturn(const TtsNotLoaded());

    manager = ModelManager(
      sttRepository: mockStt,
      slmRepository: mockSlm,
      ttsRepository: mockTts,
      gcDelay: Duration.zero, // fast tests
      loadTimeout: const Duration(seconds: 2),
    );
  });

  group('initial state', () {
    test('starts in PipelineIdle', () {
      expect(manager.phase, isA<PipelineIdle>());
    });

    test('isTransitioning is false', () {
      expect(manager.isTransitioning, isFalse);
    });
  });

  group('transitionTo sttReady', () {
    test('from idle loads STT', () async {
      final phases = <PipelinePhase>[];
      manager.phaseStream.listen(phases.add);

      await manager.transitionTo(ModelManagerTarget.sttReady);
      await Future<void>.delayed(Duration.zero);

      expect(manager.phase, isA<PipelineSttReady>());
      verify(() => mockStt.loadModel()).called(1);
      expect(phases, [isA<PipelineSttLoading>(), isA<PipelineSttReady>()]);
    });

    test('from slmReady unloads SLM then loads STT', () async {
      // Get to SlmReady first.
      await manager.transitionTo(ModelManagerTarget.slmReady);

      await manager.transitionTo(ModelManagerTarget.sttReady);

      expect(manager.phase, isA<PipelineSttReady>());
      verify(() => mockSlm.unloadModel()).called(1);
      verify(() => mockStt.loadModel()).called(1);
    });

    test('from slmTtsReady unloads TTS + SLM then loads STT', () async {
      await manager.transitionTo(ModelManagerTarget.slmTtsReady);

      await manager.transitionTo(ModelManagerTarget.sttReady);

      expect(manager.phase, isA<PipelineSttReady>());
      verify(() => mockTts.unloadModel()).called(1);
      verify(() => mockSlm.unloadModel()).called(1);
      verify(() => mockStt.loadModel()).called(1);
    });
  });

  group('transitionTo slmReady', () {
    test('from idle loads SLM', () async {
      final phases = <PipelinePhase>[];
      manager.phaseStream.listen(phases.add);

      await manager.transitionTo(ModelManagerTarget.slmReady);
      await Future<void>.delayed(Duration.zero);

      expect(manager.phase, isA<PipelineSlmReady>());
      verify(() => mockSlm.loadModel()).called(1);
      expect(phases, [isA<PipelineSlmLoading>(), isA<PipelineSlmReady>()]);
    });

    test('from sttReady unloads STT then loads SLM', () async {
      await manager.transitionTo(ModelManagerTarget.sttReady);

      await manager.transitionTo(ModelManagerTarget.slmReady);

      expect(manager.phase, isA<PipelineSlmReady>());
      verify(() => mockStt.unloadModel()).called(1);
      verify(() => mockSlm.loadModel()).called(1);
    });

    test('from slmTtsReady unloads TTS only', () async {
      await manager.transitionTo(ModelManagerTarget.slmTtsReady);

      await manager.transitionTo(ModelManagerTarget.slmReady);

      expect(manager.phase, isA<PipelineSlmReady>());
      verify(() => mockTts.unloadModel()).called(1);
      // SLM stays loaded — loadModel called only once (initial).
      verify(() => mockSlm.loadModel()).called(1);
    });
  });

  group('transitionTo slmTtsReady', () {
    test('from idle loads SLM then TTS', () async {
      await manager.transitionTo(ModelManagerTarget.slmTtsReady);

      expect(manager.phase, isA<PipelineSlmTtsReady>());
      verify(() => mockSlm.loadModel()).called(1);
      verify(() => mockTts.loadModel()).called(1);
    });

    test('from slmReady loads TTS only', () async {
      await manager.transitionTo(ModelManagerTarget.slmReady);

      await manager.transitionTo(ModelManagerTarget.slmTtsReady);

      expect(manager.phase, isA<PipelineSlmTtsReady>());
      // SLM loaded once, TTS loaded once.
      verify(() => mockSlm.loadModel()).called(1);
      verify(() => mockTts.loadModel()).called(1);
    });

    test('from sttReady unloads STT then loads SLM + TTS', () async {
      await manager.transitionTo(ModelManagerTarget.sttReady);

      await manager.transitionTo(ModelManagerTarget.slmTtsReady);

      expect(manager.phase, isA<PipelineSlmTtsReady>());
      verify(() => mockStt.unloadModel()).called(1);
      verify(() => mockSlm.loadModel()).called(1);
      verify(() => mockTts.loadModel()).called(1);
    });
  });

  group('no-op transitions', () {
    test('sttReady → sttReady is no-op', () async {
      await manager.transitionTo(ModelManagerTarget.sttReady);
      final callsBefore = verify(() => mockStt.loadModel()).callCount;

      await manager.transitionTo(ModelManagerTarget.sttReady);

      // No additional load call.
      verifyNever(() => mockStt.unloadModel());
      expect(callsBefore, 1);
    });

    test('idle → idle is no-op', () async {
      await manager.transitionTo(ModelManagerTarget.idle);
      // Unload called but models weren't loaded, so effectively no-op.
      expect(manager.phase, isA<PipelineIdle>());
    });
  });

  group('error handling', () {
    test('STT load failure emits PipelineError', () async {
      when(() => mockStt.loadModel())
          .thenThrow(Exception('STT load failed'));

      await manager.transitionTo(ModelManagerTarget.sttReady);

      expect(manager.phase, isA<PipelineError>());
      final error = manager.phase as PipelineError;
      expect(error.failure, isA<SttFailed>());
      expect(error.lastStable, isA<PipelineIdle>());
    });

    test('SLM load failure preserves lastStable', () async {
      await manager.transitionTo(ModelManagerTarget.sttReady);
      when(() => mockSlm.loadModel())
          .thenThrow(Exception('SLM OOM'));

      await manager.transitionTo(ModelManagerTarget.slmReady);

      expect(manager.phase, isA<PipelineError>());
      final error = manager.phase as PipelineError;
      expect(error.failure, isA<SlmFailed>());
      // lastStable is SttReady (the phase before transition started).
      expect(error.lastStable, isA<PipelineSttReady>());
    });

    test('TTS load failure during slmTtsReady', () async {
      await manager.transitionTo(ModelManagerTarget.slmReady);
      when(() => mockTts.loadModel())
          .thenThrow(Exception('TTS corrupted'));

      await manager.transitionTo(ModelManagerTarget.slmTtsReady);

      expect(manager.phase, isA<PipelineError>());
      final error = manager.phase as PipelineError;
      expect(error.failure, isA<TtsFailed>());
      expect(error.lastStable, isA<PipelineSlmReady>());
    });

    test('load timeout emits PipelineTimeout', () async {
      when(() => mockStt.loadModel())
          .thenAnswer((_) => Future.delayed(const Duration(seconds: 10)));

      // Manager has 2s timeout — will trigger before the 10s delay.
      await manager.transitionTo(ModelManagerTarget.sttReady);

      expect(manager.phase, isA<PipelineError>());
      final error = manager.phase as PipelineError;
      expect(error.failure, isA<PipelineTimeout>());
    });
  });

  group('concurrent transition rejection', () {
    test('throws StateError if transition already in progress', () async {
      // Make STT load take some time.
      when(() => mockStt.loadModel())
          .thenAnswer((_) => Future.delayed(const Duration(milliseconds: 50)));

      // Start first transition (don't await).
      final first = manager.transitionTo(ModelManagerTarget.sttReady);

      // Second transition should throw immediately.
      expect(
        () => manager.transitionTo(ModelManagerTarget.slmReady),
        throwsA(isA<StateError>()),
      );

      await first;
    });
  });

  group('shutdown', () {
    test('unloads all models and returns to idle', () async {
      await manager.transitionTo(ModelManagerTarget.slmTtsReady);

      await manager.shutdown();

      expect(manager.phase, isA<PipelineIdle>());
      verify(() => mockTts.unloadModel()).called(1);
      verify(() => mockSlm.unloadModel()).called(1);
      verify(() => mockStt.unloadModel()).called(1);
    });
  });
}
