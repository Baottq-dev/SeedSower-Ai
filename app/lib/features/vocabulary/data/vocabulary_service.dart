import 'package:drift/drift.dart';
import 'package:seedsower_ai/database/app_database.dart';
import 'package:seedsower_ai/database/daos/vocabulary_dao.dart';
import 'package:seedsower_ai/features/vocabulary/domain/sm2_algorithm.dart';

/// Service for learning and reviewing vocabulary with SM-2 scheduling.
class VocabularyService {
  VocabularyService({required VocabularyDao vocabularyDao})
      : _dao = vocabularyDao;

  final VocabularyDao _dao;

  /// Record a new word learned from a mission or scan.
  Future<void> learnWord({
    required String word,
    required String meaning,
    String? phonetic,
    String? exampleSentence,
    String? sourceMissionId,
  }) async {
    final existing = await _dao.findByWord(word);
    if (existing != null) return;

    await _dao.insertWord(
      VocabularyTableCompanion(
        word: Value(word.toLowerCase()),
        meaning: Value(meaning),
        phonetic: Value(phonetic),
        exampleSentence: Value(exampleSentence),
        sourceMissionId: Value(sourceMissionId),
        sm2EaseFactor: const Value(Sm2Algorithm.defaultEasiness),
        sm2IntervalDays: const Value(1),
        sm2Repetitions: const Value(0),
        nextReviewAt: Value(DateTime.now()),
        createdAt: Value(DateTime.now()),
      ),
    );
  }

  /// Process a review answer with SM-2.
  /// Quality: 0 (blackout) to 5 (perfect).
  Future<Sm2Result> reviewWord(String word, int quality) async {
    final row = await _dao.findByWord(word);
    if (row == null) {
      throw StateError('Word "$word" not found in vocabulary');
    }

    final result = Sm2Algorithm.compute(
      quality: quality,
      repetitions: row.sm2Repetitions,
      easiness: row.sm2EaseFactor,
      intervalDays: row.sm2IntervalDays,
    );

    await _dao.updateSm2(
      vocabId: row.id,
      repetitions: result.repetitions,
      easeFactor: result.easiness,
      intervalDays: result.intervalDays,
      nextReviewAt: result.nextReview,
    );

    return result;
  }

  /// Get all words due for review today.
  Future<List<VocabularyTableData>> getWordsForReview() {
    return _dao.getWordsForReview(DateTime.now());
  }

  /// Watch count of words due for review.
  Stream<int> watchReviewCount() {
    return _dao.watchWordsForReviewCount(DateTime.now());
  }
}
