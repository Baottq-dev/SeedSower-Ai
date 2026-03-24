// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vocabulary_dao.dart';

// ignore_for_file: type=lint
mixin _$VocabularyDaoMixin on DatabaseAccessor<AppDatabase> {
  $VocabularyTableTable get vocabularyTable => attachedDatabase.vocabularyTable;
  $ReviewScheduleTableTable get reviewScheduleTable =>
      attachedDatabase.reviewScheduleTable;
  VocabularyDaoManager get managers => VocabularyDaoManager(this);
}

class VocabularyDaoManager {
  final _$VocabularyDaoMixin _db;
  VocabularyDaoManager(this._db);
  $$VocabularyTableTableTableManager get vocabularyTable =>
      $$VocabularyTableTableTableManager(
        _db.attachedDatabase,
        _db.vocabularyTable,
      );
  $$ReviewScheduleTableTableTableManager get reviewScheduleTable =>
      $$ReviewScheduleTableTableTableManager(
        _db.attachedDatabase,
        _db.reviewScheduleTable,
      );
}
