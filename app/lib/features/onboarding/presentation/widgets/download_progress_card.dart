import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:seedsower_ai/core/constants/model_manifest.dart';
import 'package:seedsower_ai/core/theme/app_theme.dart';
import 'package:seedsower_ai/features/onboarding/data/model_download_state.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Shows download progress for a single AI model.
class DownloadProgressCard extends StatelessWidget {
  const DownloadProgressCard({
    super.key,
    required this.modelType,
    required this.modelName,
    required this.status,
  });

  final AiModelType modelType;
  final String modelName;
  final ModelDownloadStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final icon = switch (modelType) {
      AiModelType.stt => Icons.mic,
      AiModelType.slm => Icons.psychology,
      AiModelType.tts => Icons.volume_up,
      AiModelType.ttsVi => Icons.translate,
    };

    final subtitle = switch (modelType) {
      AiModelType.stt => l10n.sttModelLabel,
      AiModelType.slm => l10n.slmModelLabel,
      AiModelType.tts => l10n.ttsModelLabel,
      AiModelType.ttsVi => l10n.ttsViModelLabel,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: _iconColor, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        modelName,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                ),
                _StatusBadge(status: status),
              ],
            ),
            if (status is ModelDownloading) ...[
              const SizedBox(height: 12),
              _ProgressSection(status: status as ModelDownloading),
            ],
          ],
        ),
      ),
    );
  }

  Color get _iconColor => switch (status) {
        ModelComplete() => AppColors.successGreen,
        ModelFailed() => AppColors.errorRed,
        _ => AppColors.primaryGreen,
      };
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final ModelDownloadStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final (String label, Color color, IconData? icon) = switch (status) {
      ModelNotStarted() => (l10n.modelStatusWaiting, Colors.grey, null),
      ModelDownloading() => (
          l10n.modelStatusDownloading,
          AppColors.primaryGreen,
          null
        ),
      ModelVerifying() => (
          l10n.modelStatusVerifying,
          AppColors.goldenHarvest,
          null
        ),
      ModelExtracting() => (
          l10n.modelStatusExtracting,
          AppColors.goldenHarvest,
          null
        ),
      ModelComplete() => (
          l10n.modelStatusComplete,
          AppColors.successGreen,
          Icons.check_circle
        ),
      ModelFailed() => (
          l10n.modelStatusFailed,
          AppColors.errorRed,
          Icons.error_outline
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressSection extends StatelessWidget {
  const _ProgressSection({required this.status});

  final ModelDownloading status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final downloadedMb =
        (status.bytesDownloaded / (1024 * 1024)).toStringAsFixed(0);
    final totalMb = (status.totalBytes / (1024 * 1024)).toStringAsFixed(0);

    return Column(
      children: [
        LinearPercentIndicator(
          lineHeight: 8,
          percent: status.progress.clamp(0.0, 1.0),
          backgroundColor: Colors.grey[200],
          progressColor: AppColors.primaryGreen,
          barRadius: const Radius.circular(4),
          padding: EdgeInsets.zero,
          animation: false, // ignore: avoid_redundant_argument_values
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.downloadProgress(downloadedMb, totalMb),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (status.bytesPerSecond > 0)
              Text(
                '${status.speedFormatted} | ${l10n.downloadEta(status.etaFormatted)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
      ],
    );
  }
}
