import 'package:drift/drift.dart';

/// Tracks unlocked achievements and progress toward locked ones.
class AchievementTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get achievementId => text()();
  BoolColumn get unlocked =>
      boolean().withDefault(const Constant(false))();
  IntColumn get progress => integer().withDefault(const Constant(0))();
  IntColumn get target => integer()();
  DateTimeColumn get unlockedAt => dateTime().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {achievementId},
      ];
}
