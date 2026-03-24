import 'package:drift/drift.dart';

/// Stores learned vocabulary words with SM-2 spaced repetition parameters.
class VocabularyTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get word => text().withLength(min: 1, max: 100)();
  TextColumn get meaning => text()();
  TextColumn get exampleSentence => text().nullable()();
  TextColumn get phonetic => text().nullable()();
  TextColumn get sourceMissionId => text().nullable()();

  // SM-2 parameters
  IntColumn get sm2Repetitions => integer().withDefault(const Constant(0))();
  RealColumn get sm2EaseFactor =>
      real().withDefault(const Constant(2.5))();
  IntColumn get sm2IntervalDays => integer().withDefault(const Constant(1))();
  DateTimeColumn get nextReviewAt => dateTime()();
  DateTimeColumn get lastReviewedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {word},
      ];
}
