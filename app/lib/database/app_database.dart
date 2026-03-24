import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:seedsower_ai/database/daos/farm_state_dao.dart';
import 'package:seedsower_ai/database/daos/mission_progress_dao.dart';
import 'package:seedsower_ai/database/daos/review_schedule_dao.dart';
import 'package:seedsower_ai/database/daos/streak_dao.dart';
import 'package:seedsower_ai/database/daos/vocabulary_dao.dart';
import 'package:seedsower_ai/database/tables/achievement_table.dart';
import 'package:seedsower_ai/database/tables/coin_transaction_table.dart';
import 'package:seedsower_ai/database/tables/farm_state_table.dart';
import 'package:seedsower_ai/database/tables/mission_progress_table.dart';
import 'package:seedsower_ai/database/tables/review_schedule_table.dart';
import 'package:seedsower_ai/database/tables/streak_table.dart';
import 'package:seedsower_ai/database/tables/vocabulary_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    MissionProgressTable,
    VocabularyTable,
    ReviewScheduleTable,
    FarmStateTable,
    StreakTable,
    CoinTransactionTable,
    AchievementTable,
  ],
  daos: [
    MissionProgressDao,
    VocabularyDao,
    ReviewScheduleDao,
    FarmStateDao,
    StreakDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Constructor for testing with an in-memory database.
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'seedsower.sqlite'));
      return NativeDatabase.createInBackground(file);
    });
  }
}
