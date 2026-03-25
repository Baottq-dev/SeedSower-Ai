import 'package:seedsower_ai/database/daos/farm_state_dao.dart';
import 'package:seedsower_ai/database/daos/streak_dao.dart';
import 'package:seedsower_ai/database/daos/vocabulary_dao.dart';
import 'package:seedsower_ai/features/farm/domain/models/farm_overview.dart';

/// Aggregates farm state from multiple DAOs into a single view model.
class FarmRepository {
  FarmRepository({
    required FarmStateDao farmStateDao,
    required StreakDao streakDao,
    required VocabularyDao vocabularyDao,
  })  : _farmStateDao = farmStateDao,
        _streakDao = streakDao,
        _vocabularyDao = vocabularyDao;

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
  Future<void> recordActivity({
    int minutes = 0,
    int words = 0,
    int missions = 0,
  }) async {
    await _streakDao.recordToday(
      minutes: minutes,
      words: words,
      missions: missions,
    );
    final newStreak = await _streakDao.calculateCurrentStreak();
    await _farmStateDao.updateStreak(newStreak);
    await _farmStateDao.recordActivity(missions: missions, words: words);
  }
}
