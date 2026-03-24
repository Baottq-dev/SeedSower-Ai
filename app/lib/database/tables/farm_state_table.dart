import 'package:drift/drift.dart';

/// Singleton row storing the student's overall farm/gamification state.
class FarmStateTable extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get totalCoins => integer().withDefault(const Constant(0))();
  IntColumn get currentStreak =>
      integer().withDefault(const Constant(0))();
  IntColumn get longestStreak =>
      integer().withDefault(const Constant(0))();
  IntColumn get totalMissionsCompleted =>
      integer().withDefault(const Constant(0))();
  IntColumn get totalWordsLearned =>
      integer().withDefault(const Constant(0))();
  IntColumn get farmLevel => integer().withDefault(const Constant(1))();

  /// JSON-encoded list of unlocked item IDs.
  TextColumn get unlockedItems =>
      text().withDefault(const Constant('[]'))();

  DateTimeColumn get lastActiveDate => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
