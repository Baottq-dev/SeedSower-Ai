import 'package:flutter_test/flutter_test.dart';
import 'package:seedsower_ai/features/pronunciation/domain/vi_en_confusion_table.dart';

void main() {
  group('ViEnConfusionTable', () {
    group('findLikelyIntended', () {
      test('returns match for known confusion pair', () {
        final match = ViEnConfusionTable.findLikelyIntended('lice');
        expect(match, isNotNull);
        expect(match!.heard, 'lice');
        expect(match.intended, 'rice');
        expect(match.errorType, 'r_vs_l');
      });

      test('returns null for unknown word', () {
        final match = ViEnConfusionTable.findLikelyIntended('apple');
        expect(match, isNull);
      });

      test('is case-insensitive', () {
        final match = ViEnConfusionTable.findLikelyIntended('LICE');
        expect(match, isNotNull);
        expect(match!.intended, 'rice');
      });

      test('trims whitespace', () {
        final match = ViEnConfusionTable.findLikelyIntended('  lice  ');
        expect(match, isNotNull);
        expect(match!.intended, 'rice');
      });

      test('returns match when context supports confusion', () {
        final match = ViEnConfusionTable.findLikelyIntended(
          'lice',
          contextWords: ['food', 'eat'],
        );
        expect(match, isNotNull);
        expect(match!.intended, 'rice');
      });

      test('returns null when context does not support confusion', () {
        final match = ViEnConfusionTable.findLikelyIntended(
          'lice',
          contextWords: ['shampoo', 'hair'],
        );
        expect(match, isNull);
      });

      test('returns match for th_sound confusion', () {
        final match = ViEnConfusionTable.findLikelyIntended('tink');
        expect(match, isNotNull);
        expect(match!.intended, 'think');
        expect(match.errorType, 'th_sound');
      });

      test('returns match for th_voiced confusion', () {
        final match = ViEnConfusionTable.findLikelyIntended('dis');
        expect(match, isNotNull);
        expect(match!.intended, 'this');
        expect(match.errorType, 'th_voiced');
      });

      test('returns match for final_consonant confusion', () {
        final match = ViEnConfusionTable.findLikelyIntended(
          'bee',
          contextWords: ['sea', 'swim'],
        );
        expect(match, isNotNull);
        expect(match!.intended, 'beach');
        expect(match.errorType, 'final_consonant');
      });

      test('returns match for cluster confusion', () {
        final match = ViEnConfusionTable.findLikelyIntended(
          'sool',
          contextWords: ['learn', 'student'],
        );
        expect(match, isNotNull);
        expect(match!.intended, 'school');
        expect(match.errorType, 'cluster');
      });

      test('returns match without context for entry with no context hints', () {
        final match = ViEnConfusionTable.findLikelyIntended('trough');
        expect(match, isNotNull);
        expect(match!.intended, 'through');
      });
    });

    group('errorType', () {
      test('returns error type for valid pair', () {
        final type = ViEnConfusionTable.errorType('lice', 'rice');
        expect(type, 'r_vs_l');
      });

      test('returns null for unknown pair', () {
        final type = ViEnConfusionTable.errorType('apple', 'banana');
        expect(type, isNull);
      });

      test('returns null when intended word does not match', () {
        final type = ViEnConfusionTable.errorType('lice', 'dice');
        expect(type, isNull);
      });

      test('is case-insensitive', () {
        final type = ViEnConfusionTable.errorType('LICE', 'RICE');
        expect(type, 'r_vs_l');
      });
    });

    group('allMisheardWords', () {
      test('returns a non-empty list', () {
        final words = ViEnConfusionTable.allMisheardWords;
        expect(words, isNotEmpty);
        expect(words.length, greaterThanOrEqualTo(40));
      });

      test('contains known entries', () {
        final words = ViEnConfusionTable.allMisheardWords;
        expect(words, contains('lice'));
        expect(words, contains('tink'));
        expect(words, contains('bee'));
        expect(words, contains('sool'));
      });
    });
  });
}
