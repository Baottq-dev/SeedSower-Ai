import 'package:drift/drift.dart';

/// Records daily learning activity for streak calculation.
class StreakTable extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Date-only component (time portion should be midnight UTC).
  DateTimeColumn get activeDate => dateTime()();

  IntColumn get sessionsCount =>
      integer().withDefault(const Constant(1))();
  IntColumn get minutesLearned =>
      integer().withDefault(const Constant(0))();
  IntColumn get wordsReviewed =>
      integer().withDefault(const Constant(0))();
  IntColumn get missionsCompleted =>
      integer().withDefault(const Constant(0))();

  @override
  List<Set<Column>> get uniqueKeys => [
        {activeDate},
      ];
}
