import 'package:seedsower_ai/database/app_database.dart';
import 'package:seedsower_ai/database/daos/farm_state_dao.dart';
import 'package:seedsower_ai/database/daos/streak_dao.dart';
import 'package:seedsower_ai/database/daos/vocabulary_dao.dart';
import 'package:seedsower_ai/features/farm/domain/models/farm_overview.dart';

/// Aggregates farm state from multiple DAOs into a single view model.
class FarmRepository {
  FarmRepository({
    required AppDatabase database,
    required FarmStateDao farmStateDao,
    required StreakDao streakDao,
    required VocabularyDao vocabularyDao,
  })  : _db = database,
        _farmStateDao = farmStateDao,
        _streakDao = streakDao,
        _vocabularyDao = vocabularyDao;

  final AppDatabase _db;
  final FarmStateDao _farmStateDao;
  final StreakDao _streakDao;
  final VocabularyDao _vocabularyDao;

  /// Build the full farm overview.
  Future<FarmOverview> getOverview() async {
    final farmState = await _farmStateDao.getOrCreate();
    final streak = await _streakDao.calculateCurrentStreak();
    final wordsForReview =
        await _vocabularyDao.getWordsForReview(DateTime.now());
    final today = await _streakDao.getToday();

    return FarmOverview(
      totalCoins: farmState.totalCoins,
      currentStreak: streak,
      longestStreak: farmState.longestStreak,
      farmLevel: farmState.farmLevel,
      totalMissionsCompleted: farmState.totalMissionsCompleted,
      totalWordsLearned: farmState.totalWordsLearned,
      wordsForReviewCount: wordsForReview.length,
      todayMinutesLearned: today?.minutesLearned ?? 0,
    );
  }

  /// Add coins with a transaction log entry.
  Future<void> earnCoins(int amount, String reason, {String? referenceId}) {
    return _farmStateDao.updateCoins(amount, reason,
        referenceId: referenceId);
  }

  /// Record that the student was active today.
  ///
  /// All writes are wrapped in a single Drift transaction so a crash mid-way
  /// cannot leave streak, mission count, and word count in an inconsistent state.
  Future<void> recordActivity({
    int minutes = 0,
    int words = 0,
    int missions = 0,
  }) async {
    await _db.transaction(() async {
      await _streakDao.recordToday(
        minutes: minutes,
        words: words,
        missions: missions,
      );
      final newStreak = await _streakDao.calculateCurrentStreak();
      await _farmStateDao.updateStreak(newStreak);
      await _farmStateDao.recordActivity(missions: missions, words: words);

      // Recalculate farm level after mission count is updated.
      if (missions > 0) {
        final farmState = await _farmStateDao.getOrCreate();
        final newLevel = _farmLevel(farmState.totalMissionsCompleted);
        if (newLevel != farmState.farmLevel) {
          await _farmStateDao.updateLevel(newLevel);
        }
      }
    });
  }

  /// Determine farm level from total missions completed.
  ///
  /// Thresholds: 5 → Lv2, 15 → Lv3, 30 → Lv4, 50 → Lv5.
  static int _farmLevel(int totalMissions) {
    if (totalMissions >= 50) return 5;
    if (totalMissions >= 30) return 4;
    if (totalMissions >= 15) return 3;
    if (totalMissions >= 5) return 2;
    return 1;
  }
}
