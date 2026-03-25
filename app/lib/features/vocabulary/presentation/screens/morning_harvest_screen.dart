import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:seedsower_ai/core/theme/app_theme.dart';
import 'package:seedsower_ai/features/vocabulary/domain/review_state.dart';
import 'package:seedsower_ai/features/vocabulary/presentation/providers/review_provider.dart';
import 'package:seedsower_ai/features/vocabulary/presentation/widgets/review_flashcard.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Full-screen morning harvest (SM-2 review) session.
class MorningHarvestScreen extends ConsumerWidget {
  const MorningHarvestScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final phase = ref.watch(reviewProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.reviewTitle),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: switch (phase) {
        ReviewLoading() => const Center(child: CircularProgressIndicator()),
        ReviewEmpty() => _EmptyView(l10n: l10n),
        ReviewReady(:final totalWords) => _ReadyView(
            totalWords: totalWords,
            l10n: l10n,
            onStart: () => ref.read(reviewProvider.notifier).startReview(),
          ),
        ReviewInProgress(
          :final currentIndex,
          :final totalWords,
          :final showingAnswer,
          :final currentWord,
        ) =>
          Column(
            children: [
              _ProgressHeader(
                current: currentIndex + 1,
                total: totalWords,
                l10n: l10n,
              ),
              Expanded(
                child: ReviewFlashcard(
                  word: currentWord,
                  showingAnswer: showingAnswer,
                  onFlip: () =>
                      ref.read(reviewProvider.notifier).showAnswer(),
                  onRate: (q) =>
                      ref.read(reviewProvider.notifier).rateWord(q),
                ),
              ),
            ],
          ),
        ReviewComplete() => _CompleteView(
            phase: phase,
            l10n: l10n,
            onDone: () => context.pop(),
          ),
      },
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.l10n});
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_outline, size: 72,
              color: AppColors.primaryGreen),
          const SizedBox(height: 16),
          Text(l10n.reviewEmpty,
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.pop(),
            child: Text(l10n.missionContinue),
          ),
        ],
      ),
    );
  }
}

class _ReadyView extends StatelessWidget {
  const _ReadyView({
    required this.totalWords,
    required this.l10n,
    required this.onStart,
  });
  final int totalWords;
  final AppLocalizations l10n;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wb_sunny, size: 72,
                color: AppColors.goldenHarvest),
            const SizedBox(height: 16),
            Text(l10n.reviewTitle,
                style: theme.textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              l10n.reviewWordsToday(totalWords),
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: onStart,
              icon: const Icon(Icons.play_arrow),
              label: Text(l10n.missionStart),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({
    required this.current,
    required this.total,
    required this.l10n,
  });
  final int current;
  final int total;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$current / $total',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: current / total),
        ],
      ),
    );
  }
}

class _CompleteView extends StatelessWidget {
  const _CompleteView({
    required this.phase,
    required this.l10n,
    required this.onDone,
  });
  final ReviewComplete phase;
  final AppLocalizations l10n;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = (phase.accuracy * 100).round();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star, size: 72, color: AppColors.goldenHarvest),
            const SizedBox(height: 16),
            Text(l10n.reviewComplete,
                style: theme.textTheme.headlineMedium),
            const SizedBox(height: 24),
            _StatRow(
                label: l10n.reviewWordsReviewed,
                value: '${phase.wordsReviewed}'),
            _StatRow(
                label: l10n.reviewAccuracy, value: '$pct%'),
            _StatRow(
                label: l10n.reviewCoinsEarned,
                value: '+${phase.coinsEarned}',
                color: AppColors.goldenHarvest),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: onDone,
              child: Text(l10n.missionContinue),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value, this.color});
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
        ],
      ),
    );
  }
}
