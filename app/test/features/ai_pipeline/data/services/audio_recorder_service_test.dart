import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:record/record.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/audio_recorder_service.dart';

class MockAudioRecorder extends Mock implements AudioRecorder {}

void main() {
  late MockAudioRecorder mockRecorder;
  late AudioRecorderService service;

  setUpAll(() {
    registerFallbackValue(const RecordConfig());
  });

  setUp(() {
    mockRecorder = MockAudioRecorder();
    service = AudioRecorderService(recorder: mockRecorder);
  });

  group('initial state', () {
    test('isRecording is false', () {
      expect(service.isRecording, isFalse);
    });
  });

  group('hasPermission', () {
    test('delegates to AudioRecorder', () async {
      when(() => mockRecorder.hasPermission()).thenAnswer((_) async => true);
      expect(await service.hasPermission(), isTrue);
      verify(() => mockRecorder.hasPermission()).called(1);
    });

    test('returns false when denied', () async {
      when(() => mockRecorder.hasPermission()).thenAnswer((_) async => false);
      expect(await service.hasPermission(), isFalse);
    });
  });

  group('startRecording', () {
    test('starts recording with 16kHz mono WAV config', () async {
      when(() => mockRecorder.start(
            any(),
            path: any(named: 'path'),
          )).thenAnswer((_) async {});

      await service.startRecording('/tmp/test.wav');

      expect(service.isRecording, isTrue);

      final captured = verify(
        () => mockRecorder.start(
          captureAny(),
          path: '/tmp/test.wav',
        ),
      ).captured.single as RecordConfig;

      expect(captured.encoder, AudioEncoder.wav);
      expect(captured.sampleRate, 16000);
      expect(captured.numChannels, 1);
    });
  });

  group('stopRecording', () {
    test('stops and returns file path', () async {
      when(() => mockRecorder.start(any(), path: any(named: 'path')))
          .thenAnswer((_) async {});
      when(() => mockRecorder.stop())
          .thenAnswer((_) async => '/tmp/test.wav');

      await service.startRecording('/tmp/test.wav');
      final path = await service.stopRecording();

      expect(path, '/tmp/test.wav');
      expect(service.isRecording, isFalse);
    });

    test('returns null when not recording', () async {
      when(() => mockRecorder.stop()).thenAnswer((_) async => null);

      final path = await service.stopRecording();
      expect(path, isNull);
    });
  });

  group('dispose', () {
    test('stops recording if active and disposes recorder', () async {
      when(() => mockRecorder.start(any(), path: any(named: 'path')))
          .thenAnswer((_) async {});
      when(() => mockRecorder.stop()).thenAnswer((_) async => '/tmp/test.wav');
      when(() => mockRecorder.dispose()).thenAnswer((_) async {});

      await service.startRecording('/tmp/test.wav');
      await service.dispose();

      verify(() => mockRecorder.stop()).called(1);
      verify(() => mockRecorder.dispose()).called(1);
      expect(service.isRecording, isFalse);
    });

    test('disposes without stopping if not recording', () async {
      when(() => mockRecorder.dispose()).thenAnswer((_) async {});

      await service.dispose();
      verify(() => mockRecorder.dispose()).called(1);
      verifyNever(() => mockRecorder.stop());
    });
  });
}
