import 'package:drift/drift.dart';
import 'package:seedsower_ai/database/app_database.dart';
import 'package:seedsower_ai/database/tables/vocabulary_table.dart';
import 'package:seedsower_ai/database/tables/review_schedule_table.dart';

part 'vocabulary_dao.g.dart';

@DriftAccessor(tables: [VocabularyTable, ReviewScheduleTable])
class VocabularyDao extends DatabaseAccessor<AppDatabase>
    with _$VocabularyDaoMixin {
  VocabularyDao(super.db);

  /// Insert a new word. Returns the row id.
  Future<int> insertWord(VocabularyTableCompanion entry) {
    return into(vocabularyTable).insert(entry);
  }

  /// Update SM-2 parameters for a word after review.
  Future<void> updateSm2({
    required int vocabId,
    required int repetitions,
    required double easeFactor,
    required int intervalDays,
    required DateTime nextReviewAt,
  }) {
    return (update(vocabularyTable)..where((t) => t.id.equals(vocabId))).write(
      VocabularyTableCompanion(
        sm2Repetitions: Value(repetitions),
        sm2EaseFactor: Value(easeFactor),
        sm2IntervalDays: Value(intervalDays),
        nextReviewAt: Value(nextReviewAt),
        lastReviewedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Get all words due for review before the given date.
  Future<List<VocabularyTableData>> getWordsForReview(DateTime before) {
    return (select(vocabularyTable)
          ..where((t) => t.nextReviewAt.isSmallerOrEqualValue(before))
          ..orderBy([(t) => OrderingTerm.asc(t.nextReviewAt)]))
        .get();
  }

  /// Total number of words learned.
  Future<int> totalWordsLearned() async {
    final rows = await select(vocabularyTable).get();
    return rows.length;
  }

  /// Watch count of words due for review.
  Stream<int> watchWordsForReviewCount(DateTime before) {
    final query = select(vocabularyTable)
      ..where((t) => t.nextReviewAt.isSmallerOrEqualValue(before));
    return query.watch().map((rows) => rows.length);
  }

  /// Watch all words in the vocabulary.
  Stream<List<VocabularyTableData>> watchAllWords() {
    return (select(vocabularyTable)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  /// Find a word by its text.
  Future<VocabularyTableData?> findByWord(String word) {
    return (select(vocabularyTable)
          ..where((t) => t.word.equals(word.toLowerCase())))
        .getSingleOrNull();
  }
}
