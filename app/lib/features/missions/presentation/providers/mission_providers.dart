import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seedsower_ai/core/di/providers.dart';
import 'package:seedsower_ai/features/missions/data/datasources/mission_content_datasource.dart';
import 'package:seedsower_ai/features/missions/data/repositories/mission_repository.dart';
import 'package:seedsower_ai/features/missions/data/repositories/mission_repository_impl.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission.dart';

/// Content datasource for loading bundled JSON missions.
final missionContentProvider = Provider<MissionContentDatasource>((ref) {
  return MissionContentDatasource();
});

/// Repository combining content + database progress.
final missionRepositoryProvider = Provider<MissionRepository>((ref) {
  final content = ref.watch(missionContentProvider);
  final db = ref.watch(appDatabaseProvider);
  return MissionRepositoryImpl(
    contentDatasource: content,
    progressDao: db.missionProgressDao,
  );
});

/// Units for a given CEFR level. Re-fetches when level changes.
final missionUnitsProvider =
    FutureProvider.family<List<MissionUnit>, CefrLevel>((ref, level) async {
  final repo = ref.watch(missionRepositoryProvider);
  final result = await repo.getUnitsForLevel(level);
  return result.getOrElse([]);
});

/// Progress statuses for a given unit (real-time).
final unitProgressProvider =
    StreamProvider.family<Map<String, MissionStatus>, String>((ref, unitId) {
  final repo = ref.watch(missionRepositoryProvider);
  return repo.watchUnitProgress(unitId);
});
