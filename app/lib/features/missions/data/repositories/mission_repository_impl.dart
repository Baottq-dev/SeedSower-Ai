import 'package:drift/drift.dart';
import 'package:seedsower_ai/core/error/result.dart';
import 'package:seedsower_ai/database/app_database.dart';
import 'package:seedsower_ai/database/daos/mission_progress_dao.dart';
import 'package:seedsower_ai/features/missions/data/datasources/mission_content_datasource.dart';
import 'package:seedsower_ai/features/missions/data/repositories/mission_repository.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission.dart';

/// Concrete implementation combining JSON content + database progress.
class MissionRepositoryImpl implements MissionRepository {
  MissionRepositoryImpl({
    required MissionContentDatasource contentDatasource,
    required MissionProgressDao progressDao,
  })  : _content = contentDatasource,
        _progressDao = progressDao;

  final MissionContentDatasource _content;
  final MissionProgressDao _progressDao;

  @override
  Future<Result<List<MissionUnit>>> getUnitsForLevel(CefrLevel level) {
    return _content.loadUnitsForLevel(level);
  }

  @override
  Future<Result<Mission>> getMission(String missionId, CefrLevel level) {
    return _content.loadMission(missionId, level);
  }

  @override
  Future<void> saveMissionProgress({
    required String missionId,
    required String unitId,
    required int status,
    required int starsEarned,
    required int coinsEarned,
    required double bestScore,
  }) async {
    final existing = await _progressDao.getByMissionId(missionId);
    final newBest = existing != null && existing.bestScore > bestScore
        ? existing.bestScore
        : bestScore;
    final attempts = (existing?.attemptsCount ?? 0) + 1;

    await _progressDao.upsertProgress(
      MissionProgressTableCompanion(
        missionId: Value(missionId),
        unitId: Value(unitId),
        status: Value(status),
        starsEarned: Value(starsEarned),
        coinsEarned: Value(coinsEarned),
        bestScore: Value(newBest),
        attemptsCount: Value(attempts),
        completedAt:
            status == 3 ? Value(DateTime.now()) : const Value.absent(),
        lastAttemptAt: Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<MissionStatus> getMissionStatus(String missionId) async {
    final row = await _progressDao.getByMissionId(missionId);
    if (row == null) return MissionStatus.available;
    return _statusFromInt(row.status);
  }

  @override
  Stream<Map<String, MissionStatus>> watchUnitProgress(String unitId) {
    return _progressDao.watchByUnit(unitId).map((rows) {
      return {
        for (final row in rows) row.missionId: _statusFromInt(row.status),
      };
    });
  }

  static MissionStatus _statusFromInt(int value) {
    return switch (value) {
      0 => MissionStatus.locked,
      1 => MissionStatus.available,
      2 => MissionStatus.inProgress,
      3 => MissionStatus.completed,
      _ => MissionStatus.available,
    };
  }
}
