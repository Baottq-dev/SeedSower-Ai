import 'package:flutter_test/flutter_test.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission.dart';

void main() {
  group('QuizQuestion.errorCategory', () {
    test('MultipleChoiceQuestion parses errorCategory from JSON', () {
      final json = {
        'id': 'q1',
        'questionType': 'multipleChoice',
        'promptText': 'Which is correct?',
        'options': ['A', 'B'],
        'correctIndex': 0,
        'errorCategory': 'pastTense',
      };
      final q = QuizQuestion.fromJson(json) as MultipleChoiceQuestion;
      expect(q.errorCategory, 'pastTense');
    });

    test('MultipleChoiceQuestion errorCategory is null when absent', () {
      final json = {
        'id': 'q1',
        'questionType': 'multipleChoice',
        'promptText': 'Which?',
        'options': ['A', 'B'],
        'correctIndex': 0,
      };
      final q = QuizQuestion.fromJson(json) as MultipleChoiceQuestion;
      expect(q.errorCategory, isNull);
    });

    test('TypeAnswerQuestion parses errorCategory', () {
      final json = {
        'id': 'q2',
        'questionType': 'typeAnswer',
        'promptText': 'Fill: ___',
        'acceptedAnswers': ['hello'],
        'errorCategory': 'spelling',
      };
      final q = QuizQuestion.fromJson(json) as TypeAnswerQuestion;
      expect(q.errorCategory, 'spelling');
    });

    test('SentenceOrderQuestion parses errorCategory', () {
      final json = {
        'id': 'q3',
        'questionType': 'sentenceOrder',
        'promptText': 'Reorder:',
        'shuffledWords': ['is', 'This', 'house', 'my'],
        'correctOrder': [1, 0, 3, 2],
        'errorCategory': 'wordOrder',
      };
      final q = QuizQuestion.fromJson(json) as SentenceOrderQuestion;
      expect(q.errorCategory, 'wordOrder');
    });
  });

  group('WriteExercise.errorCategory', () {
    test('SentenceReorderExercise parses errorCategory', () {
      final json = {
        'id': 'w1',
        'exerciseType': 'sentenceReorder',
        'instructionVi': 'Sắp xếp:',
        'words': ['to', 'Welcome', 'village', 'my'],
        'correctSentence': 'Welcome to my village',
        'errorCategory': 'wordOrder',
      };
      final e = WriteExercise.fromJson(json) as SentenceReorderExercise;
      expect(e.errorCategory, 'wordOrder');
    });

    test('FillBlankExercise parses errorCategory', () {
      final json = {
        'id': 'w2',
        'exerciseType': 'fillBlank',
        'instructionVi': 'Điền:',
        'sentence': 'He ___ to school.',
        'answer': 'goes',
        'errorCategory': 'spelling',
      };
      final e = WriteExercise.fromJson(json) as FillBlankExercise;
      expect(e.errorCategory, 'spelling');
    });

    test('TranslateExercise parses errorCategory', () {
      final json = {
        'id': 'w3',
        'exerciseType': 'translate',
        'instructionVi': 'Dịch:',
        'sourceVi': 'Xin chào',
        'acceptedAnswers': ['Hello'],
        'errorCategory': 'other',
      };
      final e = WriteExercise.fromJson(json) as TranslateExercise;
      expect(e.errorCategory, 'other');
    });

    test('errorCategory is null when absent', () {
      final json = {
        'id': 'w4',
        'exerciseType': 'fillBlank',
        'instructionVi': 'Fill:',
        'sentence': 'My ___ is Lan.',
        'answer': 'name',
      };
      final e = WriteExercise.fromJson(json) as FillBlankExercise;
      expect(e.errorCategory, isNull);
    });
  });
}
