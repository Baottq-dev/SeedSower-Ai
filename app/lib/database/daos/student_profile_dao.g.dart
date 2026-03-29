// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_profile_dao.dart';

// ignore_for_file: type=lint
mixin _$StudentProfileDaoMixin on DatabaseAccessor<AppDatabase> {
  $StudentProfileTableTable get studentProfileTable =>
      attachedDatabase.studentProfileTable;
  StudentProfileDaoManager get managers => StudentProfileDaoManager(this);
}

class StudentProfileDaoManager {
  final _$StudentProfileDaoMixin _db;
  StudentProfileDaoManager(this._db);
  $$StudentProfileTableTableTableManager get studentProfileTable =>
      $$StudentProfileTableTableTableManager(
        _db.attachedDatabase,
        _db.studentProfileTable,
      );
}
