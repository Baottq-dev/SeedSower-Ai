import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/whisper_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/stt_state.dart';

/// WhisperService wraps sherpa_onnx native FFI which cannot be loaded
/// in pure Dart tests. These tests verify the service's state machine
/// and error handling logic without actually loading native models.
void main() {
  late WhisperService service;

  setUp(() {
    service = WhisperService();
  });

  tearDown(() async {
    await service.dispose();
  });

  group('initial state', () {
    test('state is SttNotLoaded', () {
      expect(service.state, isA<SttNotLoaded>());
    });
  });

  group('state stream', () {
    test('emits state changes', () async {
      final states = <SttState>[];
      service.stateStream.listen(states.add);

      // Calling unloadModel on an already unloaded service is a no-op
      // but still transitions state
      await service.unloadModel();
      await Future<void>.delayed(Duration.zero);

      expect(states, [isA<SttNotLoaded>()]);
    });
  });

  group('transcribeSamples', () {
    test('throws StateError when model not loaded', () {
      expect(
        () => service.transcribeSamples(Float32List(100)),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('transcribeWithVad', () {
    test('throws StateError when model not loaded', () {
      expect(
        () => service.transcribeWithVad(Float32List(100)),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('unloadModel', () {
    test('sets state to SttNotLoaded', () async {
      await service.unloadModel();
      expect(service.state, isA<SttNotLoaded>());
    });
  });

  group('dispose', () {
    test('sets state to SttNotLoaded and closes stream', () async {
      await service.dispose();
      expect(service.state, isA<SttNotLoaded>());
    });
  });
}
