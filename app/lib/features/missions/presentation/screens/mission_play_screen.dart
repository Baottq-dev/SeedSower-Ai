import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:seedsower_ai/features/ai_pipeline/presentation/providers/pipeline_providers.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission_play_state.dart';
import 'package:seedsower_ai/features/missions/presentation/providers/mission_play_provider.dart';
import 'package:seedsower_ai/features/missions/presentation/widgets/activity_progress_bar.dart';
import 'package:seedsower_ai/features/missions/presentation/widgets/language_focus_view.dart';
import 'package:seedsower_ai/features/missions/presentation/widgets/mission_summary_card.dart';
import 'package:seedsower_ai/features/missions/presentation/widgets/pre_task_view.dart';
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

    // Use SafeArea only for top/sides. Bottom is handled per-widget using
    // viewPadding.bottom so MIUI/gesture-nav phones (which report
    // padding.bottom = 0 when rendering edge-to-edge) still get correct spacing.
    return Scaffold(
      body: SafeArea(
        bottom: false,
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
                  onClose: () => _confirmExit(context),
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

  Future<void> _confirmExit(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.missionExitTitle),
        content: Text(l10n.missionExitMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.missionExitConfirm),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.pop();
    }
  }

  Widget _buildActivityView(
    MissionActivity activity,
    ActivityState activityState,
  ) {
    final notifier = ref.read(missionPlayProvider.notifier);

    return switch (activity) {
      PreTaskActivity() => () {
          final preState = activityState as PreTaskState;
          return PreTaskView(
            activity: activity,
            state: preState,
            onStart: () => notifier.nextActivity(),
          );
        }(),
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
          onComplete: (score, turns) => notifier.nextActivity(
            activityScore: score,
            roleplayTurns: turns,
          ),
        ),
      LanguageFocusActivity() => () {
          final focusState = activityState as LanguageFocusState;
          return LanguageFocusView(
            activity: activity,
            state: focusState,
            onNext: () {
              if (focusState.currentErrorIndex + 1 <
                  activity.commonErrors.length) {
                notifier.updateActivityState(
                  LanguageFocusState(
                    currentErrorIndex: focusState.currentErrorIndex + 1,
                  ),
                );
              } else {
                notifier.updateActivityState(
                  LanguageFocusState(
                    currentErrorIndex: activity.commonErrors.length - 1,
                    allReviewed: true,
                  ),
                );
              }
            },
            onComplete: () => notifier.nextActivity(),
          );
        }(),
      WritePracticeActivity(:final exercises) => () {
          final writeState = activityState as WritePracticeState;
          return WriteExerciseView(
            exercises: exercises,
            state: writeState,
            onAnswer: (correct) {
              final exercise = exercises[writeState.currentIndex];
              if (!correct) {
                notifier.recordMistake(
                  categoryKey: exercise.errorCategory,
                  wrong: exercise.instructionVi,
                );
              }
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
      ListenInputActivity(:final listenText, :final questions, :final audioAsset) => () {
          final listenState = activityState as ListenInputState;
          // Phase 1: show listening text until user taps "Đã nghe"
          if (!listenState.hasListened) {
            return _ListenTextView(
              listenText: listenText,
              audioAsset: audioAsset,
              onReady: () => notifier.updateActivityState(
                ListenInputState(
                  currentIndex: 0,
                  totalQuestions: questions.length,
                  correctCount: 0,
                  hasListened: true,
                ),
              ),
            );
          }
          // Phase 2: comprehension questions
          final quizState = ReviewQuizState(
            currentIndex: listenState.currentIndex,
            totalQuestions: questions.length,
            correctCount: listenState.correctCount,
          );
          return QuizQuestionView(
            questions: questions,
            state: quizState,
            onAnswer: (correct) {
              final question = questions[listenState.currentIndex];
              if (!correct) {
                notifier.recordMistake(
                  categoryKey: question.errorCategory,
                  wrong: question.promptText,
                );
              }
              final newCorrect = listenState.correctCount + (correct ? 1 : 0);
              if (listenState.currentIndex + 1 < listenState.totalQuestions) {
                notifier.updateActivityState(
                  ListenInputState(
                    currentIndex: listenState.currentIndex + 1,
                    totalQuestions: listenState.totalQuestions,
                    correctCount: newCorrect,
                    hasListened: true,
                  ),
                );
              } else {
                final score = newCorrect / listenState.totalQuestions;
                notifier.nextActivity(activityScore: score);
              }
            },
          );
        }(),
      ReviewQuizActivity(:final questions) => () {
          final quizState = activityState as ReviewQuizState;
          return QuizQuestionView(
            questions: questions,
            state: quizState,
            onAnswer: (correct) {
              final question = questions[quizState.currentIndex];
              if (!correct) {
                notifier.recordMistake(
                  categoryKey: question.errorCategory,
                  wrong: question.promptText,
                );
              }
              final newCorrect = quizState.correctCount + (correct ? 1 : 0);
              if (quizState.currentIndex + 1 < quizState.totalQuestions) {
                notifier.updateActivityState(
                  ReviewQuizState(
                    currentIndex: quizState.currentIndex + 1,
                    totalQuestions: quizState.totalQuestions,
                    correctCount: newCorrect,
                  ),
                );
              } else {
                final score = newCorrect / quizState.totalQuestions;
                notifier.nextActivity(activityScore: score);
              }
            },
          );
        }(),
    };
  }
}

class _ListenTextView extends ConsumerStatefulWidget {
  const _ListenTextView({
    required this.listenText,
    required this.onReady,
    this.audioAsset,
  });

  final String listenText;
  final VoidCallback onReady;
  /// Pre-generated asset path (no TTS needed). Null → fall back to on-device TTS.
  final String? audioAsset;

  @override
  ConsumerState<_ListenTextView> createState() => _ListenTextViewState();
}

class _ListenTextViewState extends ConsumerState<_ListenTextView> {
  final _player = AudioPlayer();
  bool _isReady = false;   // asset loaded or TTS done
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_prepare);
  }

  Future<void> _prepare() async {
    final asset = widget.audioAsset;
    try {
      if (asset != null) {
        // Pre-generated MP3 bundled in app — loads instantly, no model needed.
        await _player.setAudioSource(AudioSource.asset(asset));
      } else {
        // Fallback: synthesize via on-device TTS model.
        final tts = ref.read(ttsRepositoryProvider);
        final dir = await getTemporaryDirectory();
        final outputPath = '${dir.path}/listen_preview.wav';
        await tts.synthesizeToFile(widget.listenText, outputPath: outputPath);
        await _player.setFilePath(outputPath);
      }
      if (mounted) setState(() => _isReady = true);
    } catch (_) {
      // TTS unavailable — hide button, student reads only.
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _play() async {
    if (!_isReady || _isPlaying) return;
    setState(() => _isPlaying = true);
    try {
      await _player.seek(Duration.zero);
      await _player.play();
    } catch (_) {
      // ignore
      // ignore playback errors
    } finally {
      if (mounted) setState(() => _isPlaying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                Icons.headphones,
                color: theme.colorScheme.primary,
                size: 28,
              ),
              const SizedBox(width: 8),
              Text(
                l10n.listenAndRead,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              widget.listenText,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.7),
            ),
          ),
          const SizedBox(height: 16),
          if (!_isReady)
            const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            OutlinedButton.icon(
              onPressed: _isPlaying ? null : _play,
              icon: _isPlaying
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.volume_up),
              label: Text(l10n.listenPlay),
            ),
          const Spacer(),
          ElevatedButton.icon(
            onPressed: widget.onReady,
            icon: const Icon(Icons.check),
            label: Text(l10n.listenReady),
          ),
        ],
      ),
    );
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
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 40, 24, 24 + bottomPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            '${mission.targetVocabulary.length} ${l10n.missionNewWords}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          ElevatedButton.icon(
            onPressed: onStart,
            icon: const Icon(Icons.play_arrow),
            label: Text(l10n.missionStart),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => context.pop(),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );
  }
}
