import 'package:drift/drift.dart';

/// Ledger of coin earn/spend events for the gamification system.
class CoinTransactionTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get amount => integer()();

  /// One of: mission_complete, review_complete, streak_bonus, daily_dew,
  /// achievement_unlock, spend.
  TextColumn get reason => text()();

  /// Optional reference to missionId, achievementId, etc.
  TextColumn get referenceId => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

}
