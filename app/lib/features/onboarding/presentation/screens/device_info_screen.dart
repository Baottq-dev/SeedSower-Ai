import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';
import 'package:seedsower_ai/core/constants/model_manifest.dart';
import 'package:seedsower_ai/core/theme/app_theme.dart';
import 'package:seedsower_ai/core/utils/device_info.dart';
import 'package:seedsower_ai/core/utils/device_info_provider.dart';

class DeviceInfoScreen extends ConsumerWidget {
  const DeviceInfoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final memInfoAsync = ref.watch(deviceMemoryInfoProvider);
    final manifestAsync = ref.watch(tierManifestProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.deviceInfoTitle)),
      body: memInfoAsync.when(
        loading: () => Center(child: Text(l10n.loading)),
        error: (error, _) => _ErrorView(
          message: l10n.errorGeneric,
          onRetry: () => ref.invalidate(deviceMemoryInfoProvider),
        ),
        data: (memInfo) => _DeviceInfoBody(
          memInfo: memInfo,
          manifestAsync: manifestAsync,
        ),
      ),
    );
  }
}

class _DeviceInfoBody extends StatelessWidget {
  const _DeviceInfoBody({
    required this.memInfo,
    required this.manifestAsync,
  });

  final DeviceMemoryInfo memInfo;
  final AsyncValue<TierManifest> manifestAsync;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final tierName = switch (memInfo.tier) {
      DeviceTier.tier1Standard => l10n.tier1Name,
      DeviceTier.tier2Optimal => l10n.tier2Name,
      DeviceTier.tier3Basic => l10n.tier3Name,
      DeviceTier.unsupported => l10n.tierUnsupported,
    };

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.deviceTierLabel(tierName),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(l10n.totalRamLabel(
                    memInfo.totalRamGb.toStringAsFixed(1))),
                Text(l10n.availableRamLabel(
                    memInfo.availableRamGb.toStringAsFixed(1))),
                if (memInfo.tier == DeviceTier.unsupported) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.errorRed.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.warning, color: AppColors.errorRed),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(l10n.deviceWarningUnsupported),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        manifestAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const SizedBox.shrink(),
          data: (manifest) => _ModelManifestCard(manifest: manifest),
        ),
      ],
    );
  }
}

class _ModelManifestCard extends StatelessWidget {
  const _ModelManifestCard({required this.manifest});

  final TierManifest manifest;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.modelListTitle,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            for (final model in manifest.allModels) ...[
              _ModelInfoTile(model: model),
              const Divider(),
            ],
            Text(
              l10n.totalDownloadSize(
                (manifest.totalDownloadSizeBytes / (1024 * 1024))
                    .toStringAsFixed(0),
              ),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.peakRam(manifest.peakRamGb.toStringAsFixed(2)),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModelInfoTile extends StatelessWidget {
  const _ModelInfoTile({required this.model});

  final ModelInfo model;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final icon = switch (model.type) {
      AiModelType.stt => Icons.mic,
      AiModelType.slm => Icons.psychology,
      AiModelType.tts => Icons.volume_up,
      AiModelType.ttsVi => Icons.translate,
    };

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.primaryGreen),
      title: Text(l10n.modelName(model.name)),
      subtitle: Text(
        '${l10n.modelSize(model.downloadSizeMb.toStringAsFixed(0))}\n${model.description}',
      ),
      isThreeLine: true,
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: AppColors.errorRed),
          const SizedBox(height: 16),
          Text(message),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onRetry,
            child: Text(l10n.retry),
          ),
        ],
      ),
    );
  }
}
