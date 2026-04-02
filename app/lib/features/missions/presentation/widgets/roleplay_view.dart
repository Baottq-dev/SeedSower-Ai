import 'package:flutter/material.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission_play_state.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Placeholder for roleplay conversation activity. Wraps the existing ChatScreen
/// in a mission-scoped context with turn counting and vocabulary tracking.
class RoleplayView extends StatelessWidget {
  const RoleplayView({
    super.key,
    required this.activity,
    required this.state,
    required this.onComplete,
  });

  final RoleplayActivity activity;
  final RoleplayState state;
  final void Function(double score, int turns) onComplete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomPadding),
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.missionRoleplay,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(activity.scenario),
                  const SizedBox(height: 8),
                  Text(
                    '${l10n.missionYourRole}: ${activity.studentRole}',
                    style: theme.textTheme.bodySmall,
                  ),
                  Text(
                    '${l10n.missionAiRole}: ${activity.aiRole}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          Text(
            '${l10n.missionTurns}: ${state.turnCount}/${activity.minTurns}+',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Text(
            l10n.missionRoleplayComingSoon,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: () => onComplete(1.0, state.turnCount),
            child: Text(l10n.missionContinue),
          ),
        ],
      ),
    );
  }
}
