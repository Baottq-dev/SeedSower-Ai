import 'package:drift/drift.dart';
import 'package:seedsower_ai/database/app_database.dart';
import 'package:seedsower_ai/database/tables/review_schedule_table.dart';

part 'review_schedule_dao.g.dart';

@DriftAccessor(tables: [ReviewScheduleTable])
class ReviewScheduleDao extends DatabaseAccessor<AppDatabase>
    with _$ReviewScheduleDaoMixin {
  ReviewScheduleDao(super.db);

  /// Schedule a review for a vocabulary word.
  Future<int> scheduleReview(int vocabularyId, DateTime scheduledAt) {
    return into(reviewScheduleTable).insert(
      ReviewScheduleTableCompanion.insert(
        vocabularyId: vocabularyId,
        scheduledAt: scheduledAt,
      ),
    );
  }

  /// Get all reviews scheduled for today or earlier that are not completed.
  Future<List<ReviewScheduleTableData>> getPendingReviews(DateTime before) {
    return (select(reviewScheduleTable)
          ..where((t) =>
              t.scheduledAt.isSmallerOrEqualValue(before) &
              t.completed.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.scheduledAt)]))
        .get();
  }

  /// Mark a review as completed with a quality rating.
  Future<void> markCompleted(int id, int quality) {
    return (update(reviewScheduleTable)..where((t) => t.id.equals(id))).write(
      ReviewScheduleTableCompanion(
        quality: Value(quality),
        completed: const Value(true),
        completedAt: Value(DateTime.now()),
      ),
    );
  }
}
