import 'package:flutter/material.dart';
import 'package:seedsower_ai/core/theme/app_theme.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission_play_state.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Flashcard-style vocabulary warm-up: tap to flip, swipe to advance.
class VocabFlashcard extends StatelessWidget {
  const VocabFlashcard({
    super.key,
    required this.vocabItems,
    required this.state,
    required this.onFlip,
    required this.onNext,
  });

  final List<VocabItem> vocabItems;
  final VocabWarmupState state;
  final VoidCallback onFlip;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final item = vocabItems[state.currentIndex];
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomPadding),
      child: Column(
        children: [
          Text(
            '${l10n.missionVocabWarmup} (${state.currentIndex + 1}/${state.totalItems})',
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 32),
          Expanded(
            child: GestureDetector(
              onTap: onFlip,
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        item.word,
                        style: theme.textTheme.headlineLarge?.copyWith(
                          color: AppColors.primaryGreen,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (item.phonetic != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          item.phonetic!,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      if (state.showingBack) ...[
                        const Divider(height: 32),
                        Text(
                          item.meaningVi,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: AppColors.earthBrown,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          item.exampleEn,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (item.exampleVi != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            item.exampleVi!,
                            style: theme.textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ] else ...[
                        const SizedBox(height: 24),
                        Text(
                          l10n.missionTapToFlip,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onNext,
              child: Text(
                state.currentIndex + 1 < state.totalItems
                    ? l10n.missionNext
                    : l10n.missionContinue,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
