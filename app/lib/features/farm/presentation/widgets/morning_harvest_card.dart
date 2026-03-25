import 'package:flutter/material.dart';
import 'package:seedsower_ai/core/theme/app_theme.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Card prompting the student to review spaced-repetition words.
class MorningHarvestCard extends StatelessWidget {
  const MorningHarvestCard({
    super.key,
    required this.wordsForReview,
    this.onTap,
  });

  final int wordsForReview;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final hasWords = wordsForReview > 0;

    return Card(
      color: hasWords
          ? AppColors.goldenHarvest.withAlpha(25)
          : theme.colorScheme.surfaceContainerHighest,
      child: InkWell(
        onTap: hasWords ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                hasWords ? Icons.wb_sunny : Icons.check_circle,
                color: hasWords
                    ? AppColors.goldenHarvest
                    : AppColors.successGreen,
                size: 32,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.farmMorningHarvest,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hasWords
                          ? l10n.farmReviewWords(wordsForReview)
                          : l10n.farmNoReview,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (hasWords)
                const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
