import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:seedsower_ai/core/router/app_router.dart';
import 'package:seedsower_ai/core/theme/app_theme.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';
import 'package:seedsower_ai/core/utils/device_info.dart';
import 'package:seedsower_ai/core/utils/device_info_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final memInfoAsync = ref.watch(deviceMemoryInfoProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.eco,
              size: 80,
              color: AppColors.primaryGreen,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.homeTitle,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 8),
            memInfoAsync.when(
              data: (info) => _TierBadge(tier: info.tier),
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => context.push(AppRoutes.chat),
              icon: const Icon(Icons.chat),
              label: Text(l10n.homeTitle),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => context.push(AppRoutes.deviceInfo),
              icon: const Icon(Icons.memory),
              label: Text(l10n.deviceInfoTitle),
            ),
          ],
        ),
      ),
    );
  }
}

class _TierBadge extends StatelessWidget {
  const _TierBadge({required this.tier});

  final DeviceTier tier;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (tier) {
      DeviceTier.tier1Standard => ('T1: 6GB', AppColors.primaryGreen),
      DeviceTier.tier2Optimal => ('T2: 8GB+', AppColors.tier2Badge),
      DeviceTier.tier3Basic => ('T3: 4GB', AppColors.tier3Badge),
      DeviceTier.unsupported => ('N/A', AppColors.errorRed),
    };

    return Chip(
      label: Text(label, style: const TextStyle(color: Colors.white)),
      backgroundColor: color,
    );
  }
}
