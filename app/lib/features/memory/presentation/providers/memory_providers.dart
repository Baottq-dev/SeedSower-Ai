import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seedsower_ai/core/di/providers.dart';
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
