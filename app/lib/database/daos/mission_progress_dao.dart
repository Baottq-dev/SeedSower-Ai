import 'package:drift/drift.dart';
import 'package:seedsower_ai/database/app_database.dart';
import 'package:seedsower_ai/database/tables/mission_progress_table.dart';

part 'mission_progress_dao.g.dart';

@DriftAccessor(tables: [MissionProgressTable])
class MissionProgressDao extends DatabaseAccessor<AppDatabase>
    with _$MissionProgressDaoMixin {
  MissionProgressDao(super.db);

  /// Get progress for a specific mission.
  Future<MissionProgressTableData?> getByMissionId(String missionId) {
    return (select(missionProgressTable)
          ..where((t) => t.missionId.equals(missionId)))
        .getSingleOrNull();
  }

  /// Get all progress entries for a given unit.
  Future<List<MissionProgressTableData>> getByUnit(String unitId) {
    return (select(missionProgressTable)
          ..where((t) => t.unitId.equals(unitId)))
        .get();
  }

  /// Insert or update mission progress.
  Future<void> upsertProgress(MissionProgressTableCompanion entry) {
    return into(missionProgressTable).insertOnConflictUpdate(entry);
  }

  /// Watch all progress entries for a given unit (real-time updates).
  Stream<List<MissionProgressTableData>> watchByUnit(String unitId) {
    return (select(missionProgressTable)
          ..where((t) => t.unitId.equals(unitId)))
        .watch();
  }

  /// Count completed missions.
  Future<int> completedCount() async {
    final query = select(missionProgressTable)
      ..where((t) => t.status.equals(3));
    final rows = await query.get();
    return rows.length;
  }

  /// Get all mission progress entries.
  Future<List<MissionProgressTableData>> getAll() {
    return select(missionProgressTable).get();
  }
}
