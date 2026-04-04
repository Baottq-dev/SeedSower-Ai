import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/repositories/cloud_slm_repository.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/repositories/hybrid_slm_repository.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/slm_state.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/slm_repository.dart';
import 'package:seedsower_ai/features/onboarding/data/services/connectivity_service.dart';

// -- Mocks --

class MockCloudSlmRepository extends Mock implements CloudSlmRepository {}

class MockSlmRepository extends Mock implements SlmRepository {}

class MockConnectivityService extends Mock implements ConnectivityService {}

void main() {
  late MockCloudSlmRepository mockCloud;
  late MockSlmRepository mockLocal;
  late MockConnectivityService mockConnectivity;
  late HybridSlmRepository repo;

  setUp(() {
    mockCloud = MockCloudSlmRepository();
    mockLocal = MockSlmRepository();
    mockConnectivity = MockConnectivityService();

    // Default stubs
    when(() => mockCloud.loadModel()).thenAnswer((_) async {});
    when(() => mockCloud.unloadModel()).thenAnswer((_) async {});
    when(() => mockCloud.resetChat()).thenReturn(null);
    when(() => mockCloud.dispose()).thenAnswer((_) async {});
    when(() => mockCloud.state).thenReturn(const SlmReady());
    when(() => mockCloud.stateStream).thenAnswer((_) => const Stream.empty());

    when(() => mockLocal.loadModel()).thenAnswer((_) async {});
    when(() => mockLocal.unloadModel()).thenAnswer((_) async {});
    when(() => mockLocal.resetChat()).thenReturn(null);
    when(() => mockLocal.dispose()).thenAnswer((_) async {});
    when(() => mockLocal.state).thenReturn(const SlmNotLoaded());
    when(() => mockLocal.stateStream).thenAnswer((_) => const Stream.empty());

    repo = HybridSlmRepository(
      cloudRepository: mockCloud,
      localRepository: mockLocal,
      connectivityService: mockConnectivity,
    );
  });

  tearDown(() async {
    await repo.dispose();
  });

  // ------------------------------------------------------------------
  // loadModel
  // ------------------------------------------------------------------

  group('loadModel', () {
    test('uses cloud when online', () async {
      when(() => mockConnectivity.hasConnection())
          .thenAnswer((_) async => true);

      await repo.loadModel();

      verify(() => mockCloud.loadModel()).called(1);
      verifyNever(() => mockLocal.loadModel());
      expect(repo.state, isA<SlmReady>());
    });

    test('loads local model when offline', () async {
      when(() => mockConnectivity.hasConnection())
          .thenAnswer((_) async => false);
      when(() => mockLocal.state).thenReturn(const SlmReady());

      await repo.loadModel();

      verifyNever(() => mockCloud.loadModel());
      verify(() => mockLocal.loadModel()).called(1);
    });
  });

  // ------------------------------------------------------------------
  // chat — online → cloud
  // ------------------------------------------------------------------

  group('chat online', () {
    test('uses cloud when WiFi connected', () async {
      when(() => mockConnectivity.hasConnection())
          .thenAnswer((_) async => true);
      when(() => mockCloud.chat(
            any(),
            systemPrompt: any(named: 'systemPrompt'),
          )).thenAnswer((_) => Stream.fromIterable(['cloud', ' response']));
      when(() => mockCloud.state).thenReturn(const SlmReady());

      await repo.loadModel();

      final tokens = await repo.chat('Hello').toList();

      expect(tokens, ['cloud', ' response']);
    });
  });

  // ------------------------------------------------------------------
  // chat — offline → local
  // ------------------------------------------------------------------

  group('chat offline', () {
    test('uses local when offline', () async {
      when(() => mockConnectivity.hasConnection())
          .thenAnswer((_) async => false);
      when(() => mockLocal.state).thenReturn(const SlmReady());
      when(() => mockLocal.chat(
            any(),
            systemPrompt: any(named: 'systemPrompt'),
          )).thenAnswer((_) => Stream.fromIterable(['local', ' response']));

      await repo.loadModel();

      final tokens = await repo.chat('Hello').toList();

      expect(tokens, ['local', ' response']);
    });
  });

  // ------------------------------------------------------------------
  // chat — AllProvidersExhausted → local fallback
  // ------------------------------------------------------------------

  group('cloud exhausted fallback', () {
    test('falls back to local when all cloud providers exhausted', () async {
      // Start online
      when(() => mockConnectivity.hasConnection())
          .thenAnswer((_) async => true);
      await repo.loadModel();

      // Cloud throws AllProvidersExhausted
      when(() => mockCloud.chat(
            any(),
            systemPrompt: any(named: 'systemPrompt'),
          )).thenAnswer(
        (_) => Stream.error(const AllProvidersExhausted()),
      );

      // Local model is not loaded yet — needs loading
      when(() => mockLocal.state).thenReturn(const SlmNotLoaded());
      when(() => mockLocal.chat(
            any(),
            systemPrompt: any(named: 'systemPrompt'),
          )).thenAnswer((_) => Stream.fromIterable(['local', ' fallback']));

      final tokens = await repo.chat('Hello').toList();

      expect(tokens, ['local', ' fallback']);
      verify(() => mockLocal.loadModel()).called(1);
    });
  });

  // ------------------------------------------------------------------
  // resetChat
  // ------------------------------------------------------------------

  group('resetChat', () {
    test('resets both cloud and local', () {
      repo.resetChat();

      verify(() => mockCloud.resetChat()).called(1);
      verify(() => mockLocal.resetChat()).called(1);
    });
  });

  // ------------------------------------------------------------------
  // connectivity switching
  // ------------------------------------------------------------------

  group('connectivity switching', () {
    test('switches to cloud when connection restored', () async {
      // Start offline
      when(() => mockConnectivity.hasConnection())
          .thenAnswer((_) async => false);
      when(() => mockLocal.state).thenReturn(const SlmReady());
      when(() => mockLocal.chat(
            any(),
            systemPrompt: any(named: 'systemPrompt'),
          )).thenAnswer((_) => Stream.fromIterable(['offline']));

      await repo.loadModel();

      final offlineTokens = await repo.chat('Hi').toList();
      expect(offlineTokens, ['offline']);

      // Come back online
      when(() => mockConnectivity.hasConnection())
          .thenAnswer((_) async => true);
      when(() => mockCloud.state).thenReturn(const SlmReady());
      when(() => mockCloud.chat(
            any(),
            systemPrompt: any(named: 'systemPrompt'),
          )).thenAnswer((_) => Stream.fromIterable(['online']));

      final onlineTokens = await repo.chat('Hi again').toList();
      expect(onlineTokens, ['online']);
    });

    test('switches to local when connection lost mid-session', () async {
      // Start online
      when(() => mockConnectivity.hasConnection())
          .thenAnswer((_) async => true);
      when(() => mockCloud.state).thenReturn(const SlmReady());
      when(() => mockCloud.chat(
            any(),
            systemPrompt: any(named: 'systemPrompt'),
          )).thenAnswer((_) => Stream.fromIterable(['cloud']));

      await repo.loadModel();
      final cloudTokens = await repo.chat('Hi').toList();
      expect(cloudTokens, ['cloud']);

      // Go offline
      when(() => mockConnectivity.hasConnection())
          .thenAnswer((_) async => false);
      when(() => mockLocal.state).thenReturn(const SlmNotLoaded());
      when(() => mockLocal.chat(
            any(),
            systemPrompt: any(named: 'systemPrompt'),
          )).thenAnswer((_) => Stream.fromIterable(['local']));

      final localTokens = await repo.chat('Hi again').toList();
      expect(localTokens, ['local']);
      verify(() => mockLocal.loadModel()).called(1);
    });
  });

  // ------------------------------------------------------------------
  // dispose
  // ------------------------------------------------------------------

  group('dispose', () {
    test('disposes both cloud and local repositories', () async {
      await repo.dispose();

      verify(() => mockCloud.dispose()).called(1);
      verify(() => mockLocal.dispose()).called(1);
      expect(repo.state, isA<SlmNotLoaded>());
    });
  });

  // ------------------------------------------------------------------
  // generateResponse — fallback
  // ------------------------------------------------------------------

  group('generateResponse', () {
    test('uses cloud when online', () async {
      when(() => mockConnectivity.hasConnection())
          .thenAnswer((_) async => true);
      when(() => mockCloud.generateResponse(
            any(),
            systemPrompt: any(named: 'systemPrompt'),
          )).thenAnswer((_) => Stream.fromIterable(['gen']));
      when(() => mockCloud.state).thenReturn(const SlmReady());

      await repo.loadModel();

      final tokens = await repo.generateResponse('prompt').toList();
      expect(tokens, ['gen']);
    });

    test('falls back to local on AllProvidersExhausted', () async {
      when(() => mockConnectivity.hasConnection())
          .thenAnswer((_) async => true);
      await repo.loadModel();

      when(() => mockCloud.generateResponse(
            any(),
            systemPrompt: any(named: 'systemPrompt'),
          )).thenAnswer(
        (_) => Stream.error(const AllProvidersExhausted()),
      );
      when(() => mockLocal.state).thenReturn(const SlmNotLoaded());
      when(() => mockLocal.generateResponse(
            any(),
            systemPrompt: any(named: 'systemPrompt'),
          )).thenAnswer((_) => Stream.fromIterable(['local gen']));

      final tokens = await repo.generateResponse('prompt').toList();
      expect(tokens, ['local gen']);
      verify(() => mockLocal.loadModel()).called(1);
    });
  });

  // ------------------------------------------------------------------
  // unloadModel
  // ------------------------------------------------------------------

  group('unloadModel', () {
    test('unloads both repos and resets state', () async {
      when(() => mockConnectivity.hasConnection())
          .thenAnswer((_) async => true);
      await repo.loadModel();

      await repo.unloadModel();

      verify(() => mockCloud.unloadModel()).called(1);
      verify(() => mockLocal.unloadModel()).called(1);
      expect(repo.state, isA<SlmNotLoaded>());
    });
  });
}
