import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission_play_state.dart';
import 'package:seedsower_ai/features/missions/presentation/providers/mission_play_provider.dart';
import 'package:seedsower_ai/features/missions/presentation/widgets/activity_progress_bar.dart';
import 'package:seedsower_ai/features/missions/presentation/widgets/mission_summary_card.dart';
import 'package:seedsower_ai/features/missions/presentation/widgets/quiz_question_view.dart';
import 'package:seedsower_ai/features/missions/presentation/widgets/roleplay_view.dart';
import 'package:seedsower_ai/features/missions/presentation/widgets/vocab_flashcard.dart';
import 'package:seedsower_ai/features/missions/presentation/widgets/write_exercise_view.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Full-screen mission play experience.
class MissionPlayScreen extends ConsumerStatefulWidget {
  const MissionPlayScreen({
    super.key,
    required this.missionId,
    this.level = CefrLevel.a1,
  });

  final String missionId;
  final CefrLevel level;

  @override
  ConsumerState<MissionPlayScreen> createState() => _MissionPlayScreenState();
}

class _MissionPlayScreenState extends ConsumerState<MissionPlayScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref
          .read(missionPlayProvider.notifier)
          .loadMission(widget.missionId, widget.level);
    });
  }

  @override
  Widget build(BuildContext context) {
    final phase = ref.watch(missionPlayProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: switch (phase) {
          MissionLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
          MissionIntro(:final mission) => _IntroView(
              mission: mission,
              onStart: () =>
                  ref.read(missionPlayProvider.notifier).startMission(),
            ),
          ActivityInProgress(
            :final mission,
            :final activityIndex,
            :final activity,
            :final activityState,
          ) =>
            Column(
              children: [
                ActivityProgressBar(
                  current: activityIndex + 1,
                  total: mission.activities.length,
                  onClose: () => context.pop(),
                ),
                Expanded(
                  child: _buildActivityView(
                    activity,
                    activityState,
                  ),
                ),
              ],
            ),
          MissionSummary() => MissionSummaryCard(
              phase: phase,
              onContinue: () => context.pop(),
            ),
          MissionError(:final failure) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48),
                  const SizedBox(height: 16),
                  Text(failure.message),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.pop(),
                    child: Text(l10n.cancel),
                  ),
                ],
              ),
            ),
        },
      ),
    );
  }

  Widget _buildActivityView(
    MissionActivity activity,
    ActivityState activityState,
  ) {
    final notifier = ref.read(missionPlayProvider.notifier);

    return switch (activity) {
      VocabWarmupActivity(:final vocabItems) => () {
          final vocabState = activityState as VocabWarmupState;
          return VocabFlashcard(
            vocabItems: vocabItems,
            state: vocabState,
            onFlip: () {
              notifier.updateActivityState(
                VocabWarmupState(
                  currentIndex: vocabState.currentIndex,
                  totalItems: vocabItems.length,
                  showingBack: !vocabState.showingBack,
                ),
              );
            },
            onNext: () {
              if (vocabState.currentIndex + 1 < vocabState.totalItems) {
                notifier.updateActivityState(
                  VocabWarmupState(
                    currentIndex: vocabState.currentIndex + 1,
                    totalItems: vocabState.totalItems,
                  ),
                );
              } else {
                notifier.nextActivity();
              }
            },
          );
        }(),
      RoleplayActivity() => RoleplayView(
          activity: activity,
          state: activityState as RoleplayState,
          onComplete: (score) => notifier.nextActivity(activityScore: score),
        ),
      WritePracticeActivity(:final exercises) => () {
          final writeState = activityState as WritePracticeState;
          return WriteExerciseView(
            exercises: exercises,
            state: writeState,
            onAnswer: (correct) {
              final newCorrect =
                  writeState.correctCount + (correct ? 1 : 0);
              if (writeState.currentIndex + 1 < writeState.totalExercises) {
                notifier.updateActivityState(
                  WritePracticeState(
                    currentIndex: writeState.currentIndex + 1,
                    totalExercises: writeState.totalExercises,
                    correctCount: newCorrect,
                  ),
                );
              } else {
                final score = newCorrect / writeState.totalExercises;
                notifier.nextActivity(activityScore: score);
              }
            },
          );
        }(),
      ReviewQuizActivity(:final questions) ||
      ListenInputActivity(:final questions) =>
        () {
          ReviewQuizState toQuizState() {
            if (activityState is ReviewQuizState) {
              return activityState;
            }
            final listen = activityState as ListenInputState;
            return ReviewQuizState(
              currentIndex: listen.currentIndex,
              totalQuestions: questions.length,
              correctCount: listen.correctCount,
            );
          }

          final quizState = toQuizState();
          return QuizQuestionView(
            questions: questions,
            state: quizState,
            onAnswer: (correct) {
              final current = toQuizState();
              final newCorrect =
                  current.correctCount + (correct ? 1 : 0);
              if (current.currentIndex + 1 < current.totalQuestions) {
                notifier.updateActivityState(
                  ReviewQuizState(
                    currentIndex: current.currentIndex + 1,
                    totalQuestions: current.totalQuestions,
                    correctCount: newCorrect,
                  ),
                );
              } else {
                final score = newCorrect / current.totalQuestions;
                notifier.nextActivity(activityScore: score);
              }
            },
          );
        }(),
    };
  }
}

class _IntroView extends StatelessWidget {
  const _IntroView({required this.mission, required this.onStart});

  final Mission mission;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.rocket_launch,
            size: 64,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 24),
          Text(
            mission.titleKey,
            style: theme.textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            mission.descriptionKey,
            style: theme.textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            '${l10n.missionEstimatedTime}: ${mission.estimatedMinutes} ${l10n.minutes}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${mission.targetVocabulary.length} ${l10n.missionNewWords}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: onStart,
            icon: const Icon(Icons.play_arrow),
            label: Text(l10n.missionStart),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => context.pop(),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );
  }
}
