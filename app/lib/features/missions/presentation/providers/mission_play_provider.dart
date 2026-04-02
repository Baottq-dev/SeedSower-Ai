import 'dart:async' show unawaited;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seedsower_ai/core/error/result.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_state.dart';
import 'package:seedsower_ai/features/farm/presentation/providers/farm_providers.dart';
import 'package:seedsower_ai/features/memory/data/memory_repository.dart';
import 'package:seedsower_ai/features/memory/domain/models/error_category.dart';
import 'package:seedsower_ai/features/memory/domain/models/student_memory.dart'
    show SessionMode;
import 'package:seedsower_ai/features/memory/presentation/providers/memory_providers.dart';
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
  MemoryRepository get _memoryRepo => ref.read(memoryRepositoryProvider);

  DateTime? _startTime;
  final List<double> _activityScores = [];
  SessionHandle? _sessionHandle;

  /// Total actual roleplay turns across all roleplay activities in this mission.
  /// Incremented via [nextActivity] when a roleplay completes.
  int _roleplayTurns = 0;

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
    _roleplayTurns = 0;

    // Start a memory session row (fire-and-forget).
    unawaited(_startSession(current.mission.id));

    _goToActivity(current.mission, 0);
  }

  /// Advance to the next activity, or show summary if done.
  ///
  /// [roleplayTurns] should be supplied when a [RoleplayActivity] completes —
  /// it is the actual number of conversation turns the student completed.
  Future<void> nextActivity({
    double activityScore = 1.0,
    int roleplayTurns = 0,
  }) async {
    final current = state;
    if (current is! ActivityInProgress) return;

    // Only track scores for activities that actually assess the student.
    // PreTask / VocabWarmup / LanguageFocus always pass — including them would
    // inflate avgScore and skew stars/coins.
    final isScoredActivity = current.activity is! PreTaskActivity &&
        current.activity is! VocabWarmupActivity &&
        current.activity is! LanguageFocusActivity;
    if (isScoredActivity) {
      _activityScores.add(activityScore);
    }
    _roleplayTurns += roleplayTurns;

    // Persist vocabulary as soon as the student finishes the warm-up so that
    // even abandoned missions result in vocab being saved.
    if (current.activity is VocabWarmupActivity) {
      await _persistVocabulary(current.mission);
    }

    final nextIndex = current.activityIndex + 1;

    if (nextIndex < current.mission.activities.length) {
      _goToActivity(current.mission, nextIndex);
    } else {
      await _completeMission(current.mission);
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

  /// Record a wrong answer in long-term memory. Fire-and-forget — a failed
  /// write must never block mission play.
  ///
  /// [categoryKey] is the raw string from the JSON `errorCategory` field.
  /// When null the answer doesn't map to a tracked grammar pattern.
  /// [wrong] and [right] are short example strings (truncated by DAO).
  void recordMistake({
    required String? categoryKey,
    String? wrong,
    String? right,
  }) {
    if (categoryKey == null) return;
    final category = ErrorCategory.fromStorageKey(categoryKey);
    unawaited(
      _memoryRepo.recordError(category, wrong: wrong, right: right),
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

    try {
      await _repo.saveMissionProgress(
        missionId: mission.id,
        unitId: mission.unitId,
        status: 3,
        starsEarned: stars,
        coinsEarned: coins,
        bestScore: avgScore,
      );
    } catch (_) {
      // DB failure must never block the student from seeing their summary.
    }

    // Vocabulary was already persisted when VocabWarmup completed.
    // Call again here only if there was no warmup activity (defensive).
    final hasWarmup = mission.activities.any((a) => a is VocabWarmupActivity);
    if (!hasWarmup) {
      try {
        await _persistVocabulary(mission);
      } catch (_) {
        // Vocab persistence failure must not block summary.
      }
    }

    // Update farm stats: coins, streak, words, missions completed.
    try {
      final farmRepo = ref.read(farmRepositoryProvider);
      if (coins > 0) {
        await farmRepo.earnCoins(coins, 'mission', referenceId: mission.id);
      }
      await farmRepo.recordActivity(
        minutes: elapsed ~/ 60,
        words: mission.targetVocabulary.length,
        missions: 1,
      );
      ref.invalidate(farmOverviewProvider);
    } catch (_) {
      // Farm update failure must not block the student from seeing their summary.
    }

    // End memory session (fire-and-forget).
    _endSession(mission);

    state = MissionSummary(
      mission: mission,
      score: avgScore,
      starsEarned: stars,
      coinsEarned: coins,
      timeSpentSeconds: elapsed,
      newVocabLearned: mission.targetVocabulary,
    );
  }

  /// Persists all target vocabulary items for SM-2 spaced repetition review.
  Future<void> _persistVocabulary(Mission mission) {
    return Future.wait(
      mission.targetVocabulary.map(
        (vocab) => _vocabService.learnWord(
          word: vocab.word,
          meaning: vocab.meaningVi,
          phonetic: vocab.phonetic,
          exampleSentence: vocab.exampleEn,
          sourceMissionId: mission.id,
        ),
      ),
    );
  }

  /// Ends the memory session row with topic keywords extracted from the
  /// mission's target vocabulary.
  void _endSession(Mission mission) {
    final handle = _sessionHandle;
    if (handle == null) return;
    _sessionHandle = null;

    final keywords =
        mission.targetVocabulary.take(5).map((v) => v.word).toList();
    final turns = _roleplayTurns;

    unawaited(_endSessionSafe(handle, keywords, turns));
  }

  Future<void> _endSessionSafe(
    SessionHandle handle,
    List<String> keywords,
    int turns,
  ) async {
    try {
      await _memoryRepo.endSession(
        handle,
        topicKeywords: keywords,
        turnCount: turns,
      );
    } catch (_) {
      // Memory must never block mission play.
    }
  }

  Future<void> _startSession(String missionId) async {
    try {
      _sessionHandle = await _memoryRepo.startSession(
        mode: SessionMode.mission,
        missionId: missionId,
      );
    } catch (_) {
      // Memory must never block mission play.
    }
  }

  ActivityState _initialStateFor(MissionActivity activity) {
    return switch (activity) {
      PreTaskActivity() => const PreTaskState(),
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
      LanguageFocusActivity() => const LanguageFocusState(),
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
