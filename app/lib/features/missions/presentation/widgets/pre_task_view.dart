import 'package:flutter/material.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission_play_state.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Schema activation screen shown before the first activity (Ellis 2020).
/// Displays the scenario context in Vietnamese and a preview of the key
/// grammar structure to prime the student before they encounter it in context.
class PreTaskView extends StatelessWidget {
  const PreTaskView({
    super.key,
    required this.activity,
    required this.state,
    required this.onStart,
  });

  final PreTaskActivity activity;
  final PreTaskState state;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          _ActivationCard(
            question: activity.activationQuestion,
            theme: theme,
          ),
          const SizedBox(height: 16),
          _SectionCard(
            icon: Icons.play_circle_outline,
            label: l10n.preTaskTodayGoal,
            body: activity.scenarioContext,
            theme: theme,
          ),
          const SizedBox(height: 12),
          _SectionCard(
            icon: Icons.school_outlined,
            label: l10n.preTaskGoalLabel,
            body: activity.missionGoal,
            theme: theme,
          ),
          const SizedBox(height: 12),
          _GrammarPreviewCard(
            grammarPreview: activity.grammarPreview,
            label: l10n.preTaskKeyStructure,
            theme: theme,
          ),
          const SizedBox(height: 32),
          FilledButton.icon(
            onPressed: onStart,
            icon: const Icon(Icons.arrow_forward),
            label: Text(l10n.preTaskStartButton),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivationCard extends StatelessWidget {
  const _ActivationCard({required this.question, required this.theme});

  final String question;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.lightbulb_outline,
              color: theme.colorScheme.onPrimaryContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                question,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.label,
    required this.body,
    required this.theme,
  });

  final IconData icon;
  final String label;
  final String body;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(body, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _GrammarPreviewCard extends StatelessWidget {
  const _GrammarPreviewCard({
    required this.grammarPreview,
    required this.label,
    required this.theme,
  });

  final String grammarPreview;
  final String label;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.key_outlined,
                  size: 18,
                  color: theme.colorScheme.onSecondaryContainer,
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              grammarPreview,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSecondaryContainer,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
