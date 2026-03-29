// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_summary_dao.dart';

// ignore_for_file: type=lint
mixin _$SessionSummaryDaoMixin on DatabaseAccessor<AppDatabase> {
  $SessionSummaryTableTable get sessionSummaryTable =>
      attachedDatabase.sessionSummaryTable;
  SessionSummaryDaoManager get managers => SessionSummaryDaoManager(this);
}

class SessionSummaryDaoManager {
  final _$SessionSummaryDaoMixin _db;
  SessionSummaryDaoManager(this._db);
  $$SessionSummaryTableTableTableManager get sessionSummaryTable =>
      $$SessionSummaryTableTableTableManager(
        _db.attachedDatabase,
        _db.sessionSummaryTable,
      );
}
