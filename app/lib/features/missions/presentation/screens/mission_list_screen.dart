import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:seedsower_ai/core/router/app_router.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission.dart';
import 'package:seedsower_ai/features/missions/presentation/providers/mission_providers.dart';
import 'package:seedsower_ai/features/missions/presentation/widgets/unit_card.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Linear learning path showing units and their missions.
class MissionListScreen extends ConsumerWidget {
  const MissionListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unitsAsync = ref.watch(missionUnitsProvider(CefrLevel.a1));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.missionsTitle)),
      body: unitsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(l10n.errorGeneric)),
        data: (units) {
          if (units.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  l10n.missionsEmpty,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 16),
            itemCount: units.length,
            itemBuilder: (context, index) {
              final unit = units[index];
              return UnitCard(
                unit: unit,
                onMissionTap: (mission) {
                  context.push(
                    '${AppRoutes.missions}/${mission.id}'
                    '?level=${mission.cefrLevel.name}',
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
