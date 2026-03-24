import 'package:flutter/material.dart';
import 'package:seedsower_ai/core/theme/app_theme.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission.dart';
import 'package:seedsower_ai/features/missions/presentation/widgets/mission_tile.dart';

/// Expandable card showing a unit header and its missions.
class UnitCard extends StatelessWidget {
  const UnitCard({
    super.key,
    required this.unit,
    required this.onMissionTap,
  });

  final MissionUnit unit;
  final void Function(Mission) onMissionTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primaryGreen.withAlpha(30),
          child: Text(
            unit.cefrLevel.name.toUpperCase(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryGreen,
            ),
          ),
        ),
        title: Text(
          unit.titleKey,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          unit.descriptionKey,
          style: theme.textTheme.bodySmall,
        ),
        initiallyExpanded: true,
        children: [
          const Divider(height: 1),
          ...unit.missions.map(
            (mission) => MissionTile(
              mission: mission,
              onTap: () => onMissionTap(mission),
            ),
          ),
        ],
      ),
    );
  }
}
