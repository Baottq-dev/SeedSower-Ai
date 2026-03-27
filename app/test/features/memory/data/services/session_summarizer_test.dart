import 'package:flutter_test/flutter_test.dart';
import 'package:seedsower_ai/features/memory/data/services/session_summarizer.dart';

void main() {
  group('DeterministicSummarizer', () {
    const summarizer = DeterministicSummarizer();

    test('empty message list returns empty keywords', () {
      expect(summarizer.extractKeywords(const []), isEmpty);
    });

    test('messages with only stopwords return empty', () {
      expect(
        summarizer.extractKeywords(const ['the and but', 'của là và']),
        isEmpty,
      );
    });

    test('extracts content words and drops stopwords', () {
      final keywords = summarizer.extractKeywords(const [
        'I want to learn about animals and food',
        'Animals are my favorite',
      ]);
      expect(keywords, contains('animals'));
      expect(keywords, contains('food'));
      expect(keywords, isNot(contains('the')));
      expect(keywords, isNot(contains('and')));
    });

    test('orders by frequency desc, alphabetic tiebreak', () {
      final keywords = summarizer.extractKeywords(const [
        'banana banana apple cherry',
      ]);
      // banana: 2, apple: 1, cherry: 1
      expect(keywords, ['banana', 'apple', 'cherry']);
    });

    test('tokens shorter than 3 chars are ignored', () {
      final keywords = summarizer.extractKeywords(const [
        'cat dog elephant',
      ]);
      // cat (3 ok), dog (3 ok), elephant (8 ok)
      expect(keywords, containsAll(['cat', 'dog', 'elephant']));

      final shortOnly = summarizer.extractKeywords(const ['a b c it']);
      expect(shortOnly, isEmpty);
    });

    test('caps keywords at 5', () {
      final keywords = summarizer.extractKeywords(const [
        'market animals food football family school tourist longan price rice',
      ]);
      expect(keywords.length, 5);
    });

    test('handles Vietnamese content words', () {
      final keywords = summarizer.extractKeywords(const [
        'Tôi muốn học về nhãn và xoài ở chợ',
      ]);
      // "tôi", "và", "ở" are stopwords; "học", "muốn", "nhãn", "xoài",
      // "chợ" could pass length filter (>=3 chars) but "về" too short.
      expect(keywords, contains('nhãn'));
      expect(keywords, contains('xoài'));
      expect(keywords, isNot(contains('tôi')));
      expect(keywords, isNot(contains('và')));
    });

    test('punctuation is stripped from tokens', () {
      final keywords = summarizer.extractKeywords(const [
        'animals, food! market. price? animals; food: market.',
      ]);
      expect(keywords, containsAll(['animals', 'food', 'market']));
    });

    test('is deterministic — same input always same output', () {
      const input = [
        'I want to learn English for market conversations',
        'Animals and food are important words',
      ];
      final a = summarizer.extractKeywords(input);
      final b = summarizer.extractKeywords(input);
      expect(a, equals(b));
    });
  });
}
