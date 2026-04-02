import 'package:flutter/material.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission_play_state.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Post-task grammar review activity (Ellis 2006 — form-focused instruction
/// is more effective after task completion than before).
///
/// Shows:
///  1. Grammar point + Vietnamese translation
///  2. Example sentences with the target structure
///  3. Swipeable error cards: wrong → correct + Vietnamese explanation
///  4. A tip summarising the key rule
class LanguageFocusView extends StatelessWidget {
  const LanguageFocusView({
    super.key,
    required this.activity,
    required this.state,
    required this.onNext,
    required this.onComplete,
  });

  final LanguageFocusActivity activity;
  final LanguageFocusState state;

  /// Advance to the next error card.
  final VoidCallback onNext;

  /// Called when the student taps "Got it" after reviewing all cards.
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final hasErrors = activity.commonErrors.isNotEmpty;
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Grammar point header
          _GrammarHeader(
            grammarPoint: activity.grammarPoint,
            grammarPointVi: activity.grammarPointVi,
            theme: theme,
            label: l10n.languageFocusTitle,
          ),
          const SizedBox(height: 16),

          // Example sentences
          if (activity.examples.isNotEmpty)
            _ExamplesCard(
              examples: activity.examples,
              theme: theme,
            ),

          // Error cards
          if (hasErrors) ...[
            const SizedBox(height: 16),
            _ErrorCard(
              error: activity.commonErrors[state.currentErrorIndex],
              index: state.currentErrorIndex,
              total: activity.commonErrors.length,
              theme: theme,
              label: l10n.languageFocusCommonMistake,
            ),
            const SizedBox(height: 12),
            if (!state.allReviewed)
              OutlinedButton(
                onPressed: onNext,
                child: Text(
                  state.currentErrorIndex + 1 < activity.commonErrors.length
                      ? l10n.missionNext
                      : l10n.languageFocusSeeAll,
                ),
              ),
          ],

          // Tip
          if (activity.tip.isNotEmpty) ...[
            const SizedBox(height: 16),
            _TipCard(tip: activity.tip, theme: theme),
          ],

          const SizedBox(height: 24),

          // Continue button — only enabled after all error cards reviewed (or
          // if there are no errors).
          FilledButton(
            onPressed: (!hasErrors || state.allReviewed) ? onComplete : null,
            child: Text(l10n.languageFocusContinue),
          ),
        ],
      ),
    );
  }
}

class _GrammarHeader extends StatelessWidget {
  const _GrammarHeader({
    required this.grammarPoint,
    required this.grammarPointVi,
    required this.theme,
    required this.label,
  });

  final String grammarPoint;
  final String grammarPointVi;
  final ThemeData theme;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.menu_book_outlined,
                  color: theme.colorScheme.onPrimaryContainer,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              grammarPoint,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              grammarPointVi,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExamplesCard extends StatelessWidget {
  const _ExamplesCard({required this.examples, required this.theme});

  final List<String> examples;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: examples
              .map(
                (ex) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        size: 16,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          ex,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({
    required this.error,
    required this.index,
    required this.total,
    required this.theme,
    required this.label,
  });

  final CommonError error;
  final int index;
  final int total;
  final ThemeData theme;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: theme.colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.warning_amber_outlined,
                  color: theme.colorScheme.onErrorContainer,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  '$label  (${ index + 1}/$total)',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onErrorContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Wrong form
            _FormRow(
              icon: Icons.close,
              iconColor: theme.colorScheme.error,
              text: error.wrong,
              style: theme.textTheme.bodyLarge?.copyWith(
                decoration: TextDecoration.lineThrough,
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
            const SizedBox(height: 8),
            // Correct form
            _FormRow(
              icon: Icons.check,
              iconColor: Colors.green,
              text: error.correct,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
            const SizedBox(height: 10),
            // Vietnamese explanation
            Text(
              error.explanationVi,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onErrorContainer.withValues(alpha: 0.85),
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormRow extends StatelessWidget {
  const _FormRow({
    required this.icon,
    required this.iconColor,
    required this.text,
    this.style,
  });

  final IconData icon;
  final Color iconColor;
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.tip, required this.theme});

  final String tip;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.tips_and_updates_outlined,
              color: theme.colorScheme.onSecondaryContainer,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                tip,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
