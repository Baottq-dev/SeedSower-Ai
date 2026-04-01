import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seedsower_ai/core/di/providers.dart';
import 'package:seedsower_ai/database/daos/chat_messages_dao.dart';
import 'package:seedsower_ai/features/memory/data/memory_repository.dart';
import 'package:seedsower_ai/features/memory/data/services/memory_injector.dart';
import 'package:seedsower_ai/features/memory/data/services/session_summarizer.dart';
import 'package:seedsower_ai/features/memory/domain/models/student_memory.dart';

/// Facade over the 3 memory DAOs. Scoped to the app database singleton.
final memoryRepositoryProvider = Provider<MemoryRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return MemoryRepository(
    profileDao: db.studentProfileDao,
    errorDao: db.errorPatternDao,
    sessionDao: db.sessionSummaryDao,
  );
});

/// Pure function — safe to share a single instance app-wide.
final memoryInjectorProvider = Provider<MemoryInjector>((ref) {
  return MemoryInjector();
});

/// Deterministic keyword extractor. No state, single instance is fine.
final sessionSummarizerProvider = Provider<DeterministicSummarizer>((ref) {
  return const DeterministicSummarizer();
});

/// Reactive read of the current long-term memory snapshot.
///
/// Consumers that only need a one-shot read (e.g. ConversationPipeline
/// building a system prompt) should call `memoryRepositoryProvider.load()`
/// directly instead of watching this — avoids rebuild thrash.
final studentMemoryProvider = FutureProvider<StudentMemory>((ref) {
  return ref.watch(memoryRepositoryProvider).load();
});

/// Provides the [SessionSummaryDao] for direct title/delete operations.
final sessionSummaryDaoProvider = Provider((ref) =>
    ref.watch(appDatabaseProvider).sessionSummaryDao);

final chatMessagesDaoProvider = Provider<ChatMessagesDao>((ref) {
  return ref.watch(appDatabaseProvider).chatMessagesDao;
});

/// All recent sessions (up to 20), newest first, for the chat history drawer.
final allSessionsProvider = FutureProvider<List<SessionSummary>>((ref) async {
  final db = ref.watch(appDatabaseProvider);
  final rows = await db.sessionSummaryDao.allRecentSessions(limit: 20);
  return rows.map((row) {
    final keywords = (jsonDecode(row.topicKeywordsJson) as List<dynamic>)
        .whereType<String>()
        .toList(growable: false);
    return SessionSummary(
      id: row.id,
      startedAt: row.startedAt,
      mode: SessionModeX.fromStorageKey(row.mode),
      missionId: row.missionId,
      topicKeywords: keywords,
      turnCount: row.turnCount,
      errorCount: row.errorCountTotal,
      title: row.title,
    );
  }).toList(growable: false);
});
