import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seedsower_ai/core/error/result.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_state.dart';
import 'package:seedsower_ai/features/missions/data/repositories/mission_repository.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission_play_state.dart';
import 'package:seedsower_ai/features/missions/presentation/providers/mission_providers.dart';
import 'package:seedsower_ai/features/vocabulary/data/vocabulary_service.dart';
import 'package:seedsower_ai/features/vocabulary/presentation/providers/vocabulary_providers.dart';

/// Manages the state machine for playing through a mission.
class MissionPlayNotifier extends Notifier<MissionPlayPhase> {
  @override
  MissionPlayPhase build() => const MissionLoading();

  MissionRepository get _repo => ref.read(missionRepositoryProvider);
  VocabularyService get _vocabService => ref.read(vocabularyServiceProvider);

  DateTime? _startTime;
  final List<double> _activityScores = [];

  /// Load a mission and transition to the intro screen.
  Future<void> loadMission(String missionId, CefrLevel level) async {
    state = const MissionLoading();
    final result = await _repo.getMission(missionId, level);
    state = switch (result) {
      Success(:final value) => MissionIntro(mission: value),
      Err(:final failure) => MissionError(failure: failure),
    };
  }

  /// Begin playing the first activity.
  void startMission() {
    final current = state;
    if (current is! MissionIntro) return;

    _startTime = DateTime.now();
    _activityScores.clear();
    _goToActivity(current.mission, 0);
  }

  /// Advance to the next activity, or show summary if done.
  void nextActivity({double activityScore = 1.0}) {
    final current = state;
    if (current is! ActivityInProgress) return;

    _activityScores.add(activityScore);
    final nextIndex = current.activityIndex + 1;

    if (nextIndex < current.mission.activities.length) {
      _goToActivity(current.mission, nextIndex);
    } else {
      _completeMission(current.mission);
    }
  }

  /// Update the activity sub-state (e.g., flip flashcard, answer quiz).
  void updateActivityState(ActivityState newState) {
    final current = state;
    if (current is! ActivityInProgress) return;

    state = ActivityInProgress(
      mission: current.mission,
      activityIndex: current.activityIndex,
      activity: current.activity,
      activityState: newState,
    );
  }

  void _goToActivity(Mission mission, int index) {
    final activity = mission.activities[index];
    final activityState = _initialStateFor(activity);

    state = ActivityInProgress(
      mission: mission,
      activityIndex: index,
      activity: activity,
      activityState: activityState,
    );
  }

  Future<void> _completeMission(Mission mission) async {
    final elapsed = _startTime != null
        ? DateTime.now().difference(_startTime!).inSeconds
        : 0;

    final avgScore = _activityScores.isEmpty
        ? 0.0
        : _activityScores.reduce((a, b) => a + b) / _activityScores.length;

    final stars = avgScore >= 0.9
        ? 3
        : avgScore >= 0.7
            ? 2
            : avgScore >= 0.5
                ? 1
                : 0;

    final coins = stars * 10 + mission.targetVocabulary.length * 2;

    await _repo.saveMissionProgress(
      missionId: mission.id,
      unitId: mission.unitId,
      status: 3,
      starsEarned: stars,
      coinsEarned: coins,
      bestScore: avgScore,
    );

    // Persist new vocabulary for SM-2 review.
    for (final vocab in mission.targetVocabulary) {
      await _vocabService.learnWord(
        word: vocab.word,
        meaning: vocab.meaningVi,
        phonetic: vocab.phonetic,
        exampleSentence: vocab.exampleEn,
        sourceMissionId: mission.id,
      );
    }

    state = MissionSummary(
      mission: mission,
      score: avgScore,
      starsEarned: stars,
      coinsEarned: coins,
      timeSpentSeconds: elapsed,
      newVocabLearned: mission.targetVocabulary,
    );
  }

  ActivityState _initialStateFor(MissionActivity activity) {
    return switch (activity) {
      VocabWarmupActivity(:final vocabItems) => VocabWarmupState(
          currentIndex: 0,
          totalItems: vocabItems.length,
        ),
      ListenInputActivity(:final questions) => ListenInputState(
          currentIndex: 0,
          totalQuestions: questions.length,
          correctCount: 0,
        ),
      RoleplayActivity(:final minTurns, :final maxTurns) => RoleplayState(
          chatState: const ChatViewState(),
          turnCount: 0,
          minTurns: minTurns,
          maxTurns: maxTurns,
        ),
      WritePracticeActivity(:final exercises) => WritePracticeState(
          currentIndex: 0,
          totalExercises: exercises.length,
          correctCount: 0,
        ),
      ReviewQuizActivity(:final questions) => ReviewQuizState(
          currentIndex: 0,
          totalQuestions: questions.length,
          correctCount: 0,
        ),
    };
  }
}

final missionPlayProvider =
    NotifierProvider<MissionPlayNotifier, MissionPlayPhase>(
  MissionPlayNotifier.new,
);
