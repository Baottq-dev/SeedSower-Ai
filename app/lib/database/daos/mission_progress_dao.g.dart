// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mission_progress_dao.dart';

// ignore_for_file: type=lint
mixin _$MissionProgressDaoMixin on DatabaseAccessor<AppDatabase> {
  $MissionProgressTableTable get missionProgressTable =>
      attachedDatabase.missionProgressTable;
  MissionProgressDaoManager get managers => MissionProgressDaoManager(this);
}

class MissionProgressDaoManager {
  final _$MissionProgressDaoMixin _db;
  MissionProgressDaoManager(this._db);
  $$MissionProgressTableTableTableManager get missionProgressTable =>
      $$MissionProgressTableTableTableManager(
        _db.attachedDatabase,
        _db.missionProgressTable,
      );
}
