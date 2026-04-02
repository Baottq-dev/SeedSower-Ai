import 'package:flutter/material.dart';
import 'package:seedsower_ai/core/theme/app_theme.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission_play_state.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Shows mission completion results: stars, coins, time, vocab learned.
class MissionSummaryCard extends StatelessWidget {
  const MissionSummaryCard({
    super.key,
    required this.phase,
    required this.onContinue,
  });

  final MissionSummary phase;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomPadding),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.emoji_events,
            size: 64,
            color: phase.starsEarned >= 3
                ? AppColors.goldenHarvest
                : phase.starsEarned >= 1
                    ? AppColors.primaryGreen
                    : theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            l10n.missionComplete,
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 24),
          // Stars row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (i) {
              return Icon(
                i < phase.starsEarned ? Icons.star : Icons.star_border,
                size: 40,
                color: AppColors.goldenHarvest,
              );
            }),
          ),
          const SizedBox(height: 24),
          // Stats grid
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _StatItem(
                icon: Icons.monetization_on,
                value: '+${phase.coinsEarned}',
                label: l10n.missionCoins,
                color: AppColors.goldenHarvest,
              ),
              _StatItem(
                icon: Icons.timer,
                value: _formatTime(phase.timeSpentSeconds),
                label: l10n.missionTime,
                color: AppColors.earthBrown,
              ),
              _StatItem(
                icon: Icons.abc,
                value: '${phase.newVocabLearned.length}',
                label: l10n.missionNewWords,
                color: AppColors.primaryGreen,
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Score
          Text(
            '${l10n.missionScore}: ${(phase.score * 100).toInt()}%',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onContinue,
              child: Text(l10n.missionContinue),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m}m ${s}s';
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
