import 'package:drift/drift.dart';
import 'package:seedsower_ai/database/app_database.dart';
import 'package:seedsower_ai/database/tables/chat_messages_table.dart';

part 'chat_messages_dao.g.dart';

@DriftAccessor(tables: [ChatMessagesTable])
class ChatMessagesDao extends DatabaseAccessor<AppDatabase>
    with _$ChatMessagesDaoMixin {
  ChatMessagesDao(super.db);

  /// Inserts a message row. Returns the new row id.
  Future<int> insertMessage(ChatMessagesTableCompanion entry) {
    return into(chatMessagesTable).insert(entry);
  }

  /// Returns all messages for [sessionId], ordered by creation time asc.
  Future<List<ChatMessageRow>> messagesForSession(int sessionId) {
    return (select(chatMessagesTable)
          ..where((t) => t.sessionId.equals(sessionId))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  /// Sets the TTS audio path for the message with [rowId].
  Future<void> updateAudioPath(int rowId, String path) {
    return (update(chatMessagesTable)..where((t) => t.id.equals(rowId)))
        .write(ChatMessagesTableCompanion(audioPath: Value(path)));
  }
}
