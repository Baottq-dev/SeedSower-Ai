import 'package:drift/drift.dart';

/// Persists individual chat messages linked to a session_summary row.
///
/// Rows are automatically deleted via CASCADE when their parent session row
/// is deleted (e.g. by [SessionSummaryDao._trimOldRows]).
@DataClassName('ChatMessageRow')
class ChatMessagesTable extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// FK to session_summary_table(id). Cascade-delete on session removal.
  IntColumn get sessionId => integer().customConstraint(
      'NOT NULL REFERENCES session_summary_table(id) ON DELETE CASCADE')();

  /// Message sender: 'student' or 'ai'.
  TextColumn get role => text().withLength(min: 2, max: 10)();

  /// Full message content (student utterance or AI response).
  TextColumn get content => text()();

  /// True if the AI response was partially content-filtered.
  BoolColumn get isFiltered =>
      boolean().withDefault(const Constant(false))();

  /// Path to the TTS audio file (AI messages only). Null until synthesis
  /// completes, or for student/system messages.
  TextColumn get audioPath => text().nullable()();

  /// Path to a captured image (student messages only). Null for text/voice
  /// messages.
  TextColumn get imagePath => text().nullable()();

  /// When the message was added to the conversation.
  DateTimeColumn get createdAt => dateTime()();
}
