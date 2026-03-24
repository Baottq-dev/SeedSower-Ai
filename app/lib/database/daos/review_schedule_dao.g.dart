// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_schedule_dao.dart';

// ignore_for_file: type=lint
mixin _$ReviewScheduleDaoMixin on DatabaseAccessor<AppDatabase> {
  $VocabularyTableTable get vocabularyTable => attachedDatabase.vocabularyTable;
  $ReviewScheduleTableTable get reviewScheduleTable =>
      attachedDatabase.reviewScheduleTable;
  ReviewScheduleDaoManager get managers => ReviewScheduleDaoManager(this);
}

class ReviewScheduleDaoManager {
  final _$ReviewScheduleDaoMixin _db;
  ReviewScheduleDaoManager(this._db);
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
