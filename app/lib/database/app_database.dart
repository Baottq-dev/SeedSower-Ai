import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:seedsower_ai/database/daos/error_pattern_dao.dart';
import 'package:seedsower_ai/database/daos/farm_state_dao.dart';
import 'package:seedsower_ai/database/daos/mission_progress_dao.dart';
import 'package:seedsower_ai/database/daos/review_schedule_dao.dart';
import 'package:seedsower_ai/database/daos/session_summary_dao.dart';
import 'package:seedsower_ai/database/daos/streak_dao.dart';
import 'package:seedsower_ai/database/daos/student_profile_dao.dart';
import 'package:seedsower_ai/database/daos/vocabulary_dao.dart';
import 'package:seedsower_ai/database/tables/achievement_table.dart';
import 'package:seedsower_ai/database/tables/coin_transaction_table.dart';
import 'package:seedsower_ai/database/tables/error_pattern_table.dart';
import 'package:seedsower_ai/database/tables/farm_state_table.dart';
import 'package:seedsower_ai/database/tables/mission_progress_table.dart';
import 'package:seedsower_ai/database/tables/review_schedule_table.dart';
import 'package:seedsower_ai/database/tables/session_summary_table.dart';
import 'package:seedsower_ai/database/tables/streak_table.dart';
import 'package:seedsower_ai/database/tables/student_profile_table.dart';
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
    StudentProfileTable,
    ErrorPatternTable,
    SessionSummaryTable,
  ],
  daos: [
    MissionProgressDao,
    VocabularyDao,
    ReviewScheduleDao,
    FarmStateDao,
    StreakDao,
    StudentProfileDao,
    ErrorPatternDao,
    SessionSummaryDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Constructor for testing with an in-memory database.
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // Schema v2: long-term memory tables.
            await m.createTable(studentProfileTable);
            await m.createTable(errorPatternTable);
            await m.createTable(sessionSummaryTable);
          }
        },
      );

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'seedsower.sqlite'));
      return NativeDatabase.createInBackground(file);
    });
  }
}
