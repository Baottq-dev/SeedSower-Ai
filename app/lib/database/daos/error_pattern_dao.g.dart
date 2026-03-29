// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'error_pattern_dao.dart';

// ignore_for_file: type=lint
mixin _$ErrorPatternDaoMixin on DatabaseAccessor<AppDatabase> {
  $ErrorPatternTableTable get errorPatternTable =>
      attachedDatabase.errorPatternTable;
  ErrorPatternDaoManager get managers => ErrorPatternDaoManager(this);
}

class ErrorPatternDaoManager {
  final _$ErrorPatternDaoMixin _db;
  ErrorPatternDaoManager(this._db);
  $$ErrorPatternTableTableTableManager get errorPatternTable =>
      $$ErrorPatternTableTableTableManager(
        _db.attachedDatabase,
        _db.errorPatternTable,
      );
}
