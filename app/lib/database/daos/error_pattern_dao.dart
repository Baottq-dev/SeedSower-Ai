import 'package:drift/drift.dart';
import 'package:seedsower_ai/database/app_database.dart';
import 'package:seedsower_ai/database/tables/error_pattern_table.dart';

part 'error_pattern_dao.g.dart';

@DriftAccessor(tables: [ErrorPatternTable])
class ErrorPatternDao extends DatabaseAccessor<AppDatabase>
    with _$ErrorPatternDaoMixin {
  ErrorPatternDao(super.db);

  /// Increments the count for [category], updating the example pair and
  /// last-seen timestamp. Creates the row on first occurrence.
  ///
  /// Callers must pre-sanitize [exampleWrong] / [exampleRight] with
  /// `PromptGuard.stripInjectionTokens` and `ContentFilter.sanitizeInput`
  /// before invoking — this DAO only truncates length.
  Future<void> recordError({
    required String category,
    String? exampleWrong,
    String? exampleRight,
  }) async {
    final now = DateTime.now();
    final truncatedWrong = _truncate(exampleWrong, 80);
    final truncatedRight = _truncate(exampleRight, 80);

    final existing = await (select(errorPatternTable)
          ..where((t) => t.category.equals(category)))
        .getSingleOrNull();

    if (existing == null) {
      await into(errorPatternTable).insert(
        ErrorPatternTableCompanion.insert(
          category: category,
          count: const Value(1),
          exampleWrong: Value(truncatedWrong),
          exampleRight: Value(truncatedRight),
          lastSeenAt: now,
        ),
      );
      return;
    }

    await (update(errorPatternTable)..where((t) => t.id.equals(existing.id)))
        .write(
      ErrorPatternTableCompanion(
        count: Value(existing.count + 1),
        exampleWrong: truncatedWrong == null
            ? const Value.absent()
            : Value(truncatedWrong),
        exampleRight: truncatedRight == null
            ? const Value.absent()
            : Value(truncatedRight),
        lastSeenAt: Value(now),
      ),
    );
  }

  /// Returns the top [limit] error categories ordered by count desc,
  /// breaking ties by most recently seen.
  Future<List<ErrorPatternTableData>> topErrors({int limit = 3}) {
    return (select(errorPatternTable)
          ..orderBy([
            (t) => OrderingTerm.desc(t.count),
            (t) => OrderingTerm.desc(t.lastSeenAt),
          ])
          ..limit(limit))
        .get();
  }

  /// Counts distinct error categories that had their last occurrence within
  /// [start]..[end] (both inclusive).
  ///
  /// Each category whose [lastSeenAt] falls in the range is counted as one
  /// error event for that session. This is an approximation — we don't store
  /// per-event timestamps — but it is strictly better than summing the
  /// cumulative [count], which would inflate values across sessions.
  ///
  /// The range is inclusive on both ends because Drift stores DateTime as
  /// unix seconds — if a session starts, records an error, and ends all
  /// within the same second, an exclusive-end range would drop the error.
  Future<int> countInRange({
    required DateTime start,
    required DateTime end,
  }) async {
    final rows = await (select(errorPatternTable)
          ..where((t) =>
              t.lastSeenAt.isBiggerOrEqualValue(start) &
              t.lastSeenAt.isSmallerOrEqualValue(end)))
        .get();
    // Count distinct categories touched in this range, not their cumulative totals.
    return rows.length;
  }

  /// Deletes all error pattern rows (parental reset).
  Future<void> clear() => delete(errorPatternTable).go();

  static String? _truncate(String? input, int maxLen) {
    if (input == null) return null;
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;
    return trimmed.length <= maxLen ? trimmed : trimmed.substring(0, maxLen);
  }
}
