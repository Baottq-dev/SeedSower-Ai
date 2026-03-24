import 'package:drift/drift.dart';
import 'package:seedsower_ai/database/tables/vocabulary_table.dart';

/// Individual review events scheduled by the SM-2 algorithm.
class ReviewScheduleTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vocabularyId =>
      integer().references(VocabularyTable, #id)();
  DateTimeColumn get scheduledAt => dateTime()();

  /// SM-2 quality rating 0-5, set after the student rates difficulty.
  IntColumn get quality => integer().nullable()();

  BoolColumn get completed =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get completedAt => dateTime().nullable()();

}
