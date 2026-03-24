import 'package:flutter/material.dart';
import 'package:seedsower_ai/core/theme/app_theme.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// A single mission in the list, showing title, time, and status icon.
class MissionTile extends StatelessWidget {
  const MissionTile({
    super.key,
    required this.mission,
    required this.onTap,
    this.status = MissionStatus.available,
  });

  final Mission mission;
  final VoidCallback onTap;
  final MissionStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isLocked = status == MissionStatus.locked;

    return ListTile(
      enabled: !isLocked,
      onTap: isLocked ? null : onTap,
      leading: _buildStatusIcon(),
      title: Text(
        mission.titleKey,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: isLocked
              ? theme.colorScheme.onSurfaceVariant
              : null,
        ),
      ),
      subtitle: Text(
        '${mission.estimatedMinutes} ${l10n.minutes} · '
        '${mission.targetVocabulary.length} ${l10n.missionNewWords}',
        style: theme.textTheme.bodySmall,
      ),
      trailing: status == MissionStatus.completed
          ? const Icon(Icons.check_circle, color: AppColors.successGreen)
          : isLocked
              ? Icon(Icons.lock, color: theme.colorScheme.onSurfaceVariant)
              : const Icon(Icons.chevron_right),
    );
  }

  Widget _buildStatusIcon() {
    return switch (status) {
      MissionStatus.locked => const CircleAvatar(
          backgroundColor: Color(0xFFE0E0E0),
          child: Icon(Icons.lock, size: 16, color: Colors.grey),
        ),
      MissionStatus.available => const CircleAvatar(
          backgroundColor: Color(0xFFE8F5E9),
          child: Icon(Icons.play_arrow, size: 16, color: AppColors.primaryGreen),
        ),
      MissionStatus.inProgress => const CircleAvatar(
          backgroundColor: Color(0xFFFFF3E0),
          child: Icon(Icons.access_time, size: 16, color: AppColors.goldenHarvest),
        ),
      MissionStatus.completed => const CircleAvatar(
          backgroundColor: Color(0xFFE8F5E9),
          child: Icon(Icons.check, size: 16, color: AppColors.successGreen),
        ),
    };
  }
}
