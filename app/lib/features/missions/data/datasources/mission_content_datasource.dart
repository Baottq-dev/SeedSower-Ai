import 'dart:convert';

import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter/services.dart';
import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/core/error/result.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission.dart';

/// Loads mission content from bundled JSON assets.
class MissionContentDatasource {
  MissionContentDatasource({AssetBundle? assetBundle})
      : _assetBundle = assetBundle ?? rootBundle;

  final AssetBundle _assetBundle;

  /// Load all units for a given CEFR level.
  Future<Result<List<MissionUnit>>> loadUnitsForLevel(
      CefrLevel level) async {
    try {
      final path = 'assets/missions/${level.name}/units.json';
      final raw = await _assetBundle.loadString(path);
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final units = (json['units'] as List<dynamic>)
          .map((u) => MissionUnit.fromJson(u as Map<String, dynamic>))
          .toList();
      return Success(units);
    } on FlutterError {
      return Err(MissionNotFound(missionId: level.name));
    } on FormatException catch (e) {
      return Err(MissionContentCorrupted(
        missionId: '${level.name}: ${e.message}',
      ));
    }
  }

  /// Load a single mission by ID from the given CEFR level.
  Future<Result<Mission>> loadMission(
      String missionId, CefrLevel level) async {
    final unitsResult = await loadUnitsForLevel(level);
    return unitsResult.flatMap((units) {
      for (final unit in units) {
        for (final mission in unit.missions) {
          if (mission.id == missionId) {
            return Success(mission);
          }
        }
      }
      return Err(MissionNotFound(missionId: missionId));
    });
  }
}
