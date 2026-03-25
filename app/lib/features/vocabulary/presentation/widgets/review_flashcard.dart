import 'package:flutter/material.dart';
import 'package:seedsower_ai/database/app_database.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Flashcard widget showing word on front, meaning + example on back.
///
/// Taps the card to flip it; action buttons appear after flipping.
class ReviewFlashcard extends StatelessWidget {
  const ReviewFlashcard({
    super.key,
    required this.word,
    required this.showingAnswer,
    required this.onFlip,
    required this.onRate,
  });

  final VocabularyTableData word;
  final bool showingAnswer;
  final VoidCallback onFlip;

  /// Called with SM-2 quality: 0=forgot, 3=hard, 5=easy.
  final void Function(int quality) onRate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Column(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: showingAnswer ? null : onFlip,
            child: Card(
              margin: const EdgeInsets.all(24),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: showingAnswer
                      ? _AnswerSide(word: word, theme: theme)
                      : _QuestionSide(word: word, theme: theme, l10n: l10n),
                ),
              ),
            ),
          ),
        ),
        if (showingAnswer) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: _RateButton(
                    label: l10n.reviewForgot,
                    color: Colors.red.shade600,
                    onTap: () => onRate(1),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _RateButton(
                    label: l10n.reviewHard,
                    color: Colors.orange.shade600,
                    onTap: () => onRate(3),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _RateButton(
                    label: l10n.reviewEasy,
                    color: Colors.green.shade600,
                    onTap: () => onRate(5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ] else
          Padding(
            padding: const EdgeInsets.only(bottom: 32),
            child: Text(
              l10n.reviewTapToReveal,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

class _QuestionSide extends StatelessWidget {
  const _QuestionSide({
    required this.word,
    required this.theme,
    required this.l10n,
  });
  final VocabularyTableData word;
  final ThemeData theme;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          word.word,
          style: theme.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        if (word.phonetic != null) ...[
          const SizedBox(height: 8),
          Text(
            word.phonetic!,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 24),
        Text(
          l10n.reviewTapToReveal,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _AnswerSide extends StatelessWidget {
  const _AnswerSide({required this.word, required this.theme});
  final VocabularyTableData word;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          word.word,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Text(
          word.meaning,
          style: theme.textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        if (word.exampleSentence != null) ...[
          const SizedBox(height: 16),
          Text(
            '"${word.exampleSentence!}"',
            style: theme.textTheme.bodyLarge?.copyWith(
              fontStyle: FontStyle.italic,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

class _RateButton extends StatelessWidget {
  const _RateButton({
    required this.label,
    required this.color,
    required this.onTap,
  });
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onTap,
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }
}
