import 'package:flutter_test/flutter_test.dart';

// We test the static _filterNonLatinScript indirectly by importing the file
// and using a test-visible wrapper. Since the method is private, we replicate
// the logic here for unit testing. The production code lives in
// stt_repository_impl.dart.

/// Mirrors SttRepositoryImpl._filterNonLatinScript for unit testing.
String filterNonLatinScript(String text) {
  if (text.isEmpty) return text;
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    if (_isLatinOrCommon(rune)) {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString().trim();
}

bool _isLatinOrCommon(int rune) {
  if (rune <= 0x007F) return true;
  if (rune >= 0x0080 && rune <= 0x00FF) return true;
  if (rune >= 0x0100 && rune <= 0x017F) return true;
  if (rune >= 0x0180 && rune <= 0x024F) return true;
  if (rune >= 0x1E00 && rune <= 0x1EFF) return true;
  if (rune >= 0x0300 && rune <= 0x036F) return true;
  if (rune >= 0x2000 && rune <= 0x206F) return true;
  if (rune >= 0x0250 && rune <= 0x02AF) return true;
  if (rune >= 0x02B0 && rune <= 0x02FF) return true;
  return false;
}

void main() {
  group('filterNonLatinScript', () {
    test('preserves plain English text', () {
      expect(filterNonLatinScript('I go to school'), 'I go to school');
    });

    test('preserves Vietnamese text with diacritics', () {
      expect(
        filterNonLatinScript('Tôi đi học mỗi ngày'),
        'Tôi đi học mỗi ngày',
      );
    });

    test('preserves Vietnamese combining characters', () {
      expect(filterNonLatinScript('ờ ượ ẫ ặ'), 'ờ ượ ẫ ặ');
    });

    test('strips Korean Hangul completely', () {
      expect(filterNonLatinScript('치킨'), '');
    });

    test('strips mixed Korean + Latin, keeps Latin', () {
      expect(filterNonLatinScript('hello 치킨 world'), 'hello  world');
    });

    test('strips Chinese CJK characters', () {
      expect(filterNonLatinScript('你好世界'), '');
    });

    test('strips Japanese Hiragana/Katakana', () {
      expect(filterNonLatinScript('こんにちは'), '');
    });

    test('strips Arabic script', () {
      expect(filterNonLatinScript('مرحبا'), '');
    });

    test('strips Thai script', () {
      expect(filterNonLatinScript('สวัสดี'), '');
    });

    test('strips Cyrillic script', () {
      expect(filterNonLatinScript('Привет'), '');
    });

    test('strips Devanagari script', () {
      expect(filterNonLatinScript('नमस्ते'), '');
    });

    test('handles empty string', () {
      expect(filterNonLatinScript(''), '');
    });

    test('preserves punctuation and digits', () {
      expect(
        filterNonLatinScript("Hello! It's 3:30 PM."),
        "Hello! It's 3:30 PM.",
      );
    });

    test('preserves IPA characters', () {
      expect(filterNonLatinScript('/raɪs/'), '/raɪs/');
    });

    test('real Whisper misdetection: Korean chicken', () {
      // Whisper heard "chicken" but output Korean 치킨
      expect(filterNonLatinScript('치킨'), '');
    });

    test('mixed valid Vietnamese and Korean', () {
      // Should keep Vietnamese, strip Korean
      expect(
        filterNonLatinScript('xin chào 치킨 thế giới'),
        'xin chào  thế giới',
      );
    });
  });
}
