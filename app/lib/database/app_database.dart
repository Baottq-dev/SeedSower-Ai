import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:seedsower_ai/database/daos/chat_messages_dao.dart';
import 'package:seedsower_ai/database/daos/error_pattern_dao.dart';
import 'package:seedsower_ai/database/daos/farm_state_dao.dart';
import 'package:seedsower_ai/database/daos/mission_progress_dao.dart';
import 'package:seedsower_ai/database/daos/review_schedule_dao.dart';
import 'package:seedsower_ai/database/daos/session_summary_dao.dart';
import 'package:seedsower_ai/database/daos/streak_dao.dart';
import 'package:seedsower_ai/database/daos/student_profile_dao.dart';
import 'package:seedsower_ai/database/daos/vocabulary_dao.dart';
import 'package:seedsower_ai/database/tables/achievement_table.dart';
import 'package:seedsower_ai/database/tables/chat_messages_table.dart';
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
    ChatMessagesTable,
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
    ChatMessagesDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Constructor for testing with an in-memory database.
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 6;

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
          if (from < 3) {
            // Schema v3: chat message persistence for history drawer.
            await m.createTable(chatMessagesTable);
          }
          if (from < 4) {
            // Schema v4: session title for rename/auto-naming.
            await m.addColumn(
                sessionSummaryTable, sessionSummaryTable.title);
          }
          if (from < 5) {
            // Schema v5: persist TTS audio path per chat message.
            // Guard: only add column when upgrading from v3 or v4 where the
            // table already existed without audioPath. When upgrading from
            // v1/v2, createTable (from < 3) uses the current definition which
            // already includes audioPath.
            if (from >= 3) {
              await m.addColumn(
                  chatMessagesTable, chatMessagesTable.audioPath);
            }
          }
          if (from < 6) {
            // Schema v6: persist image path for photo messages.
            if (from >= 3) {
              await m.addColumn(
                  chatMessagesTable, chatMessagesTable.imagePath);
            }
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
