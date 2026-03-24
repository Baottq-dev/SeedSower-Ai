import 'package:drift/drift.dart';
import 'package:seedsower_ai/database/app_database.dart';
import 'package:seedsower_ai/database/tables/streak_table.dart';

part 'streak_dao.g.dart';

@DriftAccessor(tables: [StreakTable])
class StreakDao extends DatabaseAccessor<AppDatabase>
    with _$StreakDaoMixin {
  StreakDao(super.db);

  /// Record or update today's activity.
  Future<void> recordToday({
    int minutes = 0,
    int words = 0,
    int missions = 0,
  }) async {
    final today = _dateOnly(DateTime.now());
    final existing = await _getByDate(today);

    if (existing != null) {
      await (update(streakTable)..where((t) => t.id.equals(existing.id)))
          .write(
        StreakTableCompanion(
          sessionsCount: Value(existing.sessionsCount + 1),
          minutesLearned: Value(existing.minutesLearned + minutes),
          wordsReviewed: Value(existing.wordsReviewed + words),
          missionsCompleted: Value(existing.missionsCompleted + missions),
        ),
      );
    } else {
      await into(streakTable).insert(
        StreakTableCompanion.insert(
          activeDate: today,
          sessionsCount: const Value(1),
          minutesLearned: Value(minutes),
          wordsReviewed: Value(words),
          missionsCompleted: Value(missions),
        ),
      );
    }
  }

  /// Calculate the current consecutive-day streak ending at today.
  Future<int> calculateCurrentStreak() async {
    final rows = await (select(streakTable)
          ..orderBy([(t) => OrderingTerm.desc(t.activeDate)]))
        .get();

    if (rows.isEmpty) return 0;

    var streak = 0;
    var expectedDate = _dateOnly(DateTime.now());

    for (final row in rows) {
      final rowDate = _dateOnly(row.activeDate);
      if (rowDate == expectedDate) {
        streak++;
        expectedDate = expectedDate.subtract(const Duration(days: 1));
      } else if (rowDate ==
          expectedDate.subtract(const Duration(days: 1))) {
        // Allow checking if they missed today but had yesterday
        if (streak == 0) {
          streak++;
          expectedDate = rowDate.subtract(const Duration(days: 1));
        } else {
          break;
        }
      } else {
        break;
      }
    }

    return streak;
  }

  /// Get today's entry, if it exists.
  Future<StreakTableData?> getToday() {
    return _getByDate(_dateOnly(DateTime.now()));
  }

  /// Watch the current streak count.
  Stream<int> watchStreak() {
    return (select(streakTable)
          ..orderBy([(t) => OrderingTerm.desc(t.activeDate)]))
        .watch()
        .asyncMap((_) => calculateCurrentStreak());
  }

  Future<StreakTableData?> _getByDate(DateTime date) {
    return (select(streakTable)
          ..where((t) => t.activeDate.equals(date)))
        .getSingleOrNull();
  }

  /// Normalize a DateTime to midnight UTC for date-only comparisons.
  static DateTime _dateOnly(DateTime dt) =>
      DateTime.utc(dt.year, dt.month, dt.day);
}
