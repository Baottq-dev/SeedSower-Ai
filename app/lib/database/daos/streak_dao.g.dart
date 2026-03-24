// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'streak_dao.dart';

// ignore_for_file: type=lint
mixin _$StreakDaoMixin on DatabaseAccessor<AppDatabase> {
  $StreakTableTable get streakTable => attachedDatabase.streakTable;
  StreakDaoManager get managers => StreakDaoManager(this);
}

class StreakDaoManager {
  final _$StreakDaoMixin _db;
  StreakDaoManager(this._db);
  $$StreakTableTableTableManager get streakTable =>
      $$StreakTableTableTableManager(_db.attachedDatabase, _db.streakTable);
}
