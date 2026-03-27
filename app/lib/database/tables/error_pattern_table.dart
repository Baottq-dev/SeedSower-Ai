import 'package:drift/drift.dart';

/// Aggregated grammar/error pattern counts for the student.
///
/// One row per category (e.g. `pastTense`, `article`). `count` accumulates
/// across sessions; `exampleWrong` / `exampleRight` hold the most recent
/// pair for inclusion in the memory block (truncated, sanitized).
class ErrorPatternTable extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// One of [ErrorCategory] names, stored as text to keep Drift migrations
  /// resilient to future enum additions.
  TextColumn get category => text().withLength(min: 1, max: 32)();

  IntColumn get count => integer().withDefault(const Constant(0))();

  /// Most recent wrong form (≤80 chars, sanitized before insert).
  TextColumn get exampleWrong =>
      text().nullable().withLength(max: 80)();

  /// Most recent correction (≤80 chars, sanitized before insert).
  TextColumn get exampleRight =>
      text().nullable().withLength(max: 80)();

  DateTimeColumn get lastSeenAt => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {category},
      ];
}
