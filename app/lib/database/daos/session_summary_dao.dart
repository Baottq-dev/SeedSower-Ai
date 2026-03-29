import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:seedsower_ai/database/app_database.dart';
import 'package:seedsower_ai/database/tables/session_summary_table.dart';

part 'session_summary_dao.g.dart';

@DriftAccessor(tables: [SessionSummaryTable])
class SessionSummaryDao extends DatabaseAccessor<AppDatabase>
    with _$SessionSummaryDaoMixin {
  SessionSummaryDao(super.db);

  /// Maximum number of rows retained. Older rows are trimmed on insert.
  static const int maxRows = 20;

  /// Creates a new session row with only [mode] and [missionId] set.
  /// Returns the new row id for later [endSession] / [incrementTurn] calls.
  Future<int> startSession({
    required String mode,
    String? missionId,
  }) async {
    final id = await into(sessionSummaryTable).insert(
      SessionSummaryTableCompanion.insert(
        startedAt: DateTime.now(),
        mode: mode,
        missionId: Value(missionId),
      ),
    );
    await _trimOldRows();
    return id;
  }

  /// Marks [sessionId] as ended with the given summary data.
  Future<void> endSession({
    required int sessionId,
    required List<String> topicKeywords,
    required int turnCount,
    required int errorCountTotal,
  }) {
    return (update(sessionSummaryTable)
          ..where((t) => t.id.equals(sessionId)))
        .write(
      SessionSummaryTableCompanion(
        endedAt: Value(DateTime.now()),
        topicKeywordsJson: Value(jsonEncode(topicKeywords.take(5).toList())),
        turnCount: Value(turnCount),
        errorCountTotal: Value(errorCountTotal),
      ),
    );
  }

  /// Returns the most recent [limit] sessions (ended or in-progress),
  /// ordered by startedAt desc with id desc as tiebreaker (Drift stores
  /// DateTime as unix seconds, so sessions started in the same second
  /// need id-based ordering to preserve insert order).
  Future<List<SessionSummaryTableData>> recentSessions({int limit = 3}) {
    return (select(sessionSummaryTable)
          ..orderBy([
            (t) => OrderingTerm.desc(t.startedAt),
            (t) => OrderingTerm.desc(t.id),
          ])
          ..limit(limit))
        .get();
  }

  /// Returns a single session row by [id], or `null` if not found.
  Future<SessionSummaryTableData?> getById(int id) {
    return (select(sessionSummaryTable)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  /// Same as [recentSessions] but with a higher default limit (20) for use
  /// by the chat history drawer.
  Future<List<SessionSummaryTableData>> allRecentSessions(
      {int limit = 20}) {
    return recentSessions(limit: limit);
  }

  /// Updates the human-readable [title] of [sessionId].
  Future<void> updateTitle(int sessionId, String title) {
    return (update(sessionSummaryTable)
          ..where((t) => t.id.equals(sessionId)))
        .write(SessionSummaryTableCompanion(title: Value(title)));
  }

  /// Permanently deletes [sessionId] and all associated chat messages
  /// (cascade handled by the FK constraint on ChatMessagesTable).
  Future<void> deleteSession(int sessionId) {
    return (delete(sessionSummaryTable)
          ..where((t) => t.id.equals(sessionId)))
        .go();
  }

  /// Deletes all session summary rows (parental reset).
  Future<void> clear() => delete(sessionSummaryTable).go();

  /// Keeps at most [maxRows] rows. Called after each insert.
  Future<void> _trimOldRows() async {
    final all = await (select(sessionSummaryTable)
          ..orderBy([
            (t) => OrderingTerm.desc(t.startedAt),
            (t) => OrderingTerm.desc(t.id),
          ]))
        .get();
    if (all.length <= maxRows) return;
    final idsToDelete = all.skip(maxRows).map((r) => r.id).toList();
    await (delete(sessionSummaryTable)
          ..where((t) => t.id.isIn(idsToDelete)))
        .go();
  }
}
