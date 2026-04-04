import 'package:flutter_test/flutter_test.dart';
import 'package:seedsower_ai/core/utils/text_segmenter.dart';

void main() {
  group('TextSegmenter.stripMarkdown', () {
    test('strips bold markers', () {
      expect(
        TextSegmenter.stripMarkdown('This is **bold** text'),
        'This is bold text',
      );
    });

    test('strips multiple bold markers', () {
      expect(
        TextSegmenter.stripMarkdown('**Hello** and **World**'),
        'Hello and World',
      );
    });

    test('strips bold markers around quoted text', () {
      expect(
        TextSegmenter.stripMarkdown('**"The Tortoise and the Hare"**'),
        '"The Tortoise and the Hare"',
      );
    });

    test('leaves text without markdown unchanged', () {
      expect(
        TextSegmenter.stripMarkdown('No markdown here'),
        'No markdown here',
      );
    });

    test('handles empty string', () {
      expect(TextSegmenter.stripMarkdown(''), '');
    });

    test('strips bold in Vietnamese mixed text', () {
      expect(
        TextSegmenter.stripMarkdown(
          'Từ **go** nghĩa là "đi". Ví dụ: **I go to school.**',
        ),
        'Từ go nghĩa là "đi". Ví dụ: I go to school.',
      );
    });

    test('handles [EN] tags alongside markdown', () {
      final text = '[EN]**Hello**[/EN] nghĩa là xin chào.';
      // stripMarkdown only strips markdown, not tags
      expect(
        TextSegmenter.stripMarkdown(text),
        '[EN]Hello[/EN] nghĩa là xin chào.',
      );
    });

    test('preserves single asterisks that are not italic markers', () {
      // Lone asterisks (e.g., multiplication) should remain
      expect(
        TextSegmenter.stripMarkdown('2 * 3 = 6'),
        '2 * 3 = 6',
      );
    });
  });

  group('TextSegmenter.splitAtFirstEnBlock', () {
    test('splits at first [/EN] when EN content is long enough', () {
      const text =
          '[EN]tape dispenser[/EN] là dụng cụ dán băng keo. '
          'Ví dụ: [EN]Please pass me the tape dispenser.[/EN]';
      final (part1, part2) = TextSegmenter.splitAtFirstEnBlock(text);
      expect(part1, '[EN]tape dispenser[/EN]');
      expect(part2,
          ' là dụng cụ dán băng keo. Ví dụ: [EN]Please pass me the tape dispenser.[/EN]');
    });

    test('returns (text, null) when no [EN] tag present', () {
      const text = 'Đây là câu tiếng Việt thuần túy.';
      final (part1, part2) = TextSegmenter.splitAtFirstEnBlock(text);
      expect(part1, text);
      expect(part2, isNull);
    });

    test('returns (text, null) when EN content is fewer than 10 chars', () {
      // "fan" is too short — splitting would waste a synthesis call.
      const text = '[EN]fan[/EN] có nghĩa là quạt điện.';
      final (part1, part2) = TextSegmenter.splitAtFirstEnBlock(text);
      expect(part1, text);
      expect(part2, isNull);
    });

    test('returns (text, null) when part2 is whitespace-only', () {
      const text = 'Xin chào [EN]electric fan[/EN]    ';
      final (part1, part2) = TextSegmenter.splitAtFirstEnBlock(text);
      expect(part1, text);
      expect(part2, isNull);
    });

    test('part1 ends exactly at [/EN] close tag', () {
      const text = '[EN]water bottle[/EN] và thêm nội dung';
      final (part1, _) = TextSegmenter.splitAtFirstEnBlock(text);
      expect(part1.endsWith('[/EN]'), isTrue);
    });
  });
}
