import 'package:seedsower_ai/core/error/result.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission.dart';

/// Abstract interface for mission data access.
abstract class MissionRepository {
  /// Get all units for a CEFR level, with progress merged in.
  Future<Result<List<MissionUnit>>> getUnitsForLevel(CefrLevel level);

  /// Get a single mission by ID.
  Future<Result<Mission>> getMission(String missionId, CefrLevel level);

  /// Save mission progress after completion.
  Future<void> saveMissionProgress({
    required String missionId,
    required String unitId,
    required int status,
    required int starsEarned,
    required int coinsEarned,
    required double bestScore,
  });

  /// Get progress status for a specific mission.
  Future<MissionStatus> getMissionStatus(String missionId);

  /// Watch all progress entries for a given unit.
  Stream<Map<String, MissionStatus>> watchUnitProgress(String unitId);
}
