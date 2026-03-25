/// Immutable view model for the farm dashboard.
class FarmOverview {
  const FarmOverview({
    required this.totalCoins,
    required this.currentStreak,
    required this.longestStreak,
    required this.farmLevel,
    required this.totalMissionsCompleted,
    required this.totalWordsLearned,
    required this.wordsForReviewCount,
    required this.todayMinutesLearned,
  });

  final int totalCoins;
  final int currentStreak;
  final int longestStreak;
  final int farmLevel;
  final int totalMissionsCompleted;
  final int totalWordsLearned;
  final int wordsForReviewCount;
  final int todayMinutesLearned;

  static const empty = FarmOverview(
    totalCoins: 0,
    currentStreak: 0,
    longestStreak: 0,
    farmLevel: 1,
    totalMissionsCompleted: 0,
    totalWordsLearned: 0,
    wordsForReviewCount: 0,
    todayMinutesLearned: 0,
  );
}
