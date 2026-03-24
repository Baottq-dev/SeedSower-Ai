import 'package:drift/drift.dart';

/// Tracks per-mission completion status, scores, and attempt history.
class MissionProgressTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get missionId => text().withLength(min: 1, max: 64)();
  TextColumn get unitId => text().withLength(min: 1, max: 32)();

  /// 0=locked, 1=available, 2=inProgress, 3=completed.
  IntColumn get status => integer().withDefault(const Constant(1))();

  IntColumn get starsEarned => integer().withDefault(const Constant(0))();
  IntColumn get coinsEarned => integer().withDefault(const Constant(0))();
  IntColumn get attemptsCount => integer().withDefault(const Constant(0))();
  RealColumn get bestScore => real().withDefault(const Constant(0.0))();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get lastAttemptAt => dateTime().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {missionId},
      ];
}
