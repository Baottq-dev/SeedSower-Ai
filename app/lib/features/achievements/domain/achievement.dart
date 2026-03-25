/// A predefined achievement the student can unlock.
class Achievement {
  const Achievement({
    required this.id,
    required this.titleKey,
    required this.descriptionKey,
    required this.iconName,
    required this.threshold,
    required this.type,
  });

  final String id;
  final String titleKey;
  final String descriptionKey;
  final String iconName;
  final int threshold;
  final AchievementType type;
}

enum AchievementType {
  wordsLearned,
  missionsCompleted,
  streakDays,
  coinsEarned,
  perfectMissions,
}

/// Predefined achievement list — unlocked progressively.
const achievements = [
  Achievement(
    id: 'first_seed',
    titleKey: 'First Seed',
    descriptionKey: 'Learn your first English word',
    iconName: 'seed',
    threshold: 1,
    type: AchievementType.wordsLearned,
  ),
  Achievement(
    id: 'word_sprout',
    titleKey: 'Word Sprout',
    descriptionKey: 'Learn 10 English words',
    iconName: 'sprout',
    threshold: 10,
    type: AchievementType.wordsLearned,
  ),
  Achievement(
    id: 'word_garden',
    titleKey: 'Word Garden',
    descriptionKey: 'Learn 50 English words',
    iconName: 'garden',
    threshold: 50,
    type: AchievementType.wordsLearned,
  ),
  Achievement(
    id: 'word_forest',
    titleKey: 'Word Forest',
    descriptionKey: 'Learn 200 English words',
    iconName: 'forest',
    threshold: 200,
    type: AchievementType.wordsLearned,
  ),
  Achievement(
    id: 'first_harvest',
    titleKey: 'First Harvest',
    descriptionKey: 'Complete your first mission',
    iconName: 'harvest',
    threshold: 1,
    type: AchievementType.missionsCompleted,
  ),
  Achievement(
    id: 'busy_farmer',
    titleKey: 'Busy Farmer',
    descriptionKey: 'Complete 10 missions',
    iconName: 'farmer',
    threshold: 10,
    type: AchievementType.missionsCompleted,
  ),
  Achievement(
    id: 'steady_rain',
    titleKey: 'Steady Rain',
    descriptionKey: 'Maintain a 7-day learning streak',
    iconName: 'rain',
    threshold: 7,
    type: AchievementType.streakDays,
  ),
  Achievement(
    id: 'monsoon',
    titleKey: 'Monsoon Season',
    descriptionKey: 'Maintain a 30-day learning streak',
    iconName: 'monsoon',
    threshold: 30,
    type: AchievementType.streakDays,
  ),
  Achievement(
    id: 'perfect_star',
    titleKey: 'Perfect Star',
    descriptionKey: 'Get 3 stars on a mission',
    iconName: 'star',
    threshold: 1,
    type: AchievementType.perfectMissions,
  ),
];
