import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:seedsower_ai/core/theme/app_theme.dart';
import 'package:seedsower_ai/features/farm/presentation/providers/farm_providers.dart';
import 'package:seedsower_ai/features/farm/presentation/widgets/farm_stat_card.dart';
import 'package:seedsower_ai/features/farm/presentation/widgets/morning_harvest_card.dart';
import 'package:seedsower_ai/features/farm/presentation/widgets/streak_badge.dart';
import 'package:seedsower_ai/core/router/app_router.dart';
import 'package:seedsower_ai/features/shell/main_shell.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Main farm dashboard — the student's home base.
class FarmScreen extends ConsumerWidget {
  const FarmScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final overviewAsync = ref.watch(farmOverviewProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.farmTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: overviewAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text(l10n.errorGeneric)),
        data: (overview) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(farmOverviewProvider);
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Streak + coins header
              Row(
                children: [
                  StreakBadge(streak: overview.currentStreak),
                  const Spacer(),
                  Row(
                    children: [
                      const Icon(Icons.monetization_on,
                          color: AppColors.goldenHarvest, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        '${overview.totalCoins}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Morning harvest (review words)
              MorningHarvestCard(
                wordsForReview: overview.wordsForReviewCount,
                onTap: () => context.push(AppRoutes.review),
              ),
              const SizedBox(height: 16),

              // Quick actions
              Row(
                children: [
                  Expanded(
                    child: _ActionButton(
                      icon: Icons.menu_book,
                      label: l10n.farmStartLearning,
                      color: AppColors.primaryGreen,
                      onTap: () => ref
                          .read(shellTabProvider.notifier)
                          .setTab(ShellTab.missions),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ActionButton(
                      icon: Icons.chat,
                      label: l10n.farmFreeChat,
                      color: AppColors.earthBrown,
                      onTap: () => ref
                          .read(shellTabProvider.notifier)
                          .setTab(ShellTab.chat),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Stats grid
              Text(
                l10n.farmTitle,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FarmStatCard(
                      icon: Icons.abc,
                      value: '${overview.totalWordsLearned}',
                      label: l10n.farmWords,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FarmStatCard(
                      icon: Icons.check_circle,
                      value: '${overview.totalMissionsCompleted}',
                      label: l10n.farmMissions,
                      color: AppColors.earthBrown,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FarmStatCard(
                      icon: Icons.local_fire_department,
                      value: '${overview.longestStreak}',
                      label: l10n.farmStreak,
                      color: AppColors.goldenHarvest,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FarmStatCard(
                      icon: Icons.terrain,
                      value: l10n.farmLevel(overview.farmLevel),
                      label: l10n.farmTitle,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withAlpha(25),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
