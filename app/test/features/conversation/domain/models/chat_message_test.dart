import 'package:flutter_test/flutter_test.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_message.dart';

void main() {
  final now = DateTime(2026, 4, 10, 10);

  group('StudentMessage', () {
    test('creates with all fields', () {
      final msg = StudentMessage(
        id: 'msg_1',
        text: 'Hello teacher',
        timestamp: now,
        originalAudioPath: '/tmp/audio.wav',
      );
      expect(msg.id, 'msg_1');
      expect(msg.text, 'Hello teacher');
      expect(msg.timestamp, now);
      expect(msg.originalAudioPath, '/tmp/audio.wav');
    });

    test('creates without audio path', () {
      final msg = StudentMessage(
        id: 'msg_2',
        text: 'I go school yesterday',
        timestamp: now,
      );
      expect(msg.originalAudioPath, isNull);
    });
  });

  group('AiMessage', () {
    test('creates with streaming flag', () {
      final msg = AiMessage(
        id: 'msg_3',
        text: 'Hello! How can I help',
        timestamp: now,
        isStreaming: true,
      );
      expect(msg.isStreaming, isTrue);
      expect(msg.audioPath, isNull);
    });

    test('creates with audio path', () {
      final msg = AiMessage(
        id: 'msg_4',
        text: 'Hello!',
        timestamp: now,
        audioPath: '/tmp/tts/response.wav',
      );
      expect(msg.audioPath, '/tmp/tts/response.wav');
      expect(msg.isStreaming, isFalse);
    });
  });

  group('SystemMessage', () {
    test('creates with text', () {
      final msg = SystemMessage(
        id: 'sys_1',
        text: 'Injection blocked',
        timestamp: now,
      );
      expect(msg.text, 'Injection blocked');
    });
  });

  group('pattern matching', () {
    test('switch covers all subtypes', () {
      final messages = <ChatMessage>[
        StudentMessage(id: '1', text: 'Hi', timestamp: now),
        AiMessage(id: '2', text: 'Hello!', timestamp: now),
        SystemMessage(id: '3', text: 'Info', timestamp: now),
      ];

      final types = messages.map((m) => switch (m) {
            StudentMessage() => 'student',
            AiMessage() => 'ai',
            SystemMessage() => 'system',
          });

      expect(types, ['student', 'ai', 'system']);
    });
  });
}
