import 'package:drift/drift.dart';

/// A compact summary of a past learning session.
///
/// Used by the long-term memory block to remind the SLM of what the student
/// was doing in the last 2-3 sessions. Capped at 20 rows; older rows are
/// cleaned up on insert.
class SessionSummaryTable extends Table {
  IntColumn get id => integer().autoIncrement()();

  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();

  /// One of [SessionMode] names: `freeChat`, `mission`, `scan`.
  TextColumn get mode => text().withLength(min: 1, max: 16)();

  /// Mission id if [mode] = `mission`.
  TextColumn get missionId => text().nullable()();

  /// JSON-encoded ≤5 topic keywords extracted by [DeterministicSummarizer].
  TextColumn get topicKeywordsJson =>
      text().withDefault(const Constant('[]'))();

  IntColumn get turnCount => integer().withDefault(const Constant(0))();
  IntColumn get errorCountTotal =>
      integer().withDefault(const Constant(0))();

  /// Human-readable chat title. Auto-generated from the first student message;
  /// editable by the user via the chat history drawer.
  TextColumn get title => text().nullable()();
}
