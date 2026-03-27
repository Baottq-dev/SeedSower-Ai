import 'package:drift/drift.dart';

/// Singleton row storing the student's profile used for long-term
/// memory injection into the SLM system prompt.
///
/// Privacy: `displayName` is opt-in. Default builds keep it null so no
/// PII is ever sent to cloud LLM providers. `interests` is a JSON-encoded
/// list of short keywords (≤5 items) chosen by the student.
class StudentProfileTable extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();

  /// Optional opt-in name. Null by default.
  TextColumn get displayName =>
      text().nullable().withLength(max: 40)();

  /// CEFR level: A1, A2, B1, B2. Defaults to A1 at first launch; updated
  /// as the student completes missions at higher levels.
  TextColumn get cefrLevel =>
      text().withLength(min: 2, max: 2).withDefault(const Constant('A1'))();

  /// JSON-encoded list of ≤5 interest keywords, e.g. `["animals","football"]`.
  TextColumn get interestsJson =>
      text().withDefault(const Constant('[]'))();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
