import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_state.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission.dart';

/// State machine for playing through a mission's activities.
sealed class MissionPlayPhase {
  const MissionPlayPhase();
}

/// Loading mission content from JSON.
final class MissionLoading extends MissionPlayPhase {
  const MissionLoading();
}

/// Mission loaded, showing intro/description before starting.
final class MissionIntro extends MissionPlayPhase {
  const MissionIntro({required this.mission});
  final Mission mission;
}

/// Currently playing through an activity.
final class ActivityInProgress extends MissionPlayPhase {
  const ActivityInProgress({
    required this.mission,
    required this.activityIndex,
    required this.activity,
    required this.activityState,
  });

  final Mission mission;
  final int activityIndex;
  final MissionActivity activity;
  final ActivityState activityState;
}

/// All activities finished — showing results.
final class MissionSummary extends MissionPlayPhase {
  const MissionSummary({
    required this.mission,
    required this.score,
    required this.starsEarned,
    required this.coinsEarned,
    required this.timeSpentSeconds,
    required this.newVocabLearned,
  });

  final Mission mission;

  /// Overall score from 0.0 to 1.0.
  final double score;
  final int starsEarned;
  final int coinsEarned;
  final int timeSpentSeconds;
  final List<VocabItem> newVocabLearned;
}

/// An error occurred while loading or playing the mission.
final class MissionError extends MissionPlayPhase {
  const MissionError({required this.failure});
  final Failure failure;
}

// -- Per-activity states --

/// Sub-state for the currently active activity.
sealed class ActivityState {
  const ActivityState();
}

/// Pre-task schema activation state.
final class PreTaskState extends ActivityState {
  const PreTaskState({this.acknowledged = false});

  /// True once the student taps "Start Learning".
  final bool acknowledged;
}

/// Flashcard vocabulary warm-up state.
final class VocabWarmupState extends ActivityState {
  const VocabWarmupState({
    required this.currentIndex,
    required this.totalItems,
    this.showingBack = false,
  });

  final int currentIndex;
  final int totalItems;
  final bool showingBack;
}

/// Listen-and-answer state.
final class ListenInputState extends ActivityState {
  const ListenInputState({
    required this.currentIndex,
    required this.totalQuestions,
    required this.correctCount,
    this.hasListened = false,
  });

  final int currentIndex;
  final int totalQuestions;
  final int correctCount;
  final bool hasListened;
}

/// Roleplay conversation state (wraps the existing chat state).
final class RoleplayState extends ActivityState {
  const RoleplayState({
    required this.chatState,
    required this.turnCount,
    required this.minTurns,
    required this.maxTurns,
    this.vocabUsed = const [],
  });

  final ChatViewState chatState;
  final int turnCount;
  final int minTurns;
  final int maxTurns;
  final List<String> vocabUsed;
}

/// Writing exercise state.
final class WritePracticeState extends ActivityState {
  const WritePracticeState({
    required this.currentIndex,
    required this.totalExercises,
    required this.correctCount,
  });

  final int currentIndex;
  final int totalExercises;
  final int correctCount;
}

/// Review quiz state.
final class ReviewQuizState extends ActivityState {
  const ReviewQuizState({
    required this.currentIndex,
    required this.totalQuestions,
    required this.correctCount,
    this.selectedAnswer,
  });

  final int currentIndex;
  final int totalQuestions;
  final int correctCount;

  /// Index of the currently selected answer (for MCQ), null if none selected.
  final int? selectedAnswer;
}

/// Language Focus post-task grammar review state.
final class LanguageFocusState extends ActivityState {
  const LanguageFocusState({
    this.currentErrorIndex = 0,
    this.allReviewed = false,
  });

  /// Index of the error card currently shown.
  final int currentErrorIndex;

  /// True once the student has swiped through all error cards.
  final bool allReviewed;
}
