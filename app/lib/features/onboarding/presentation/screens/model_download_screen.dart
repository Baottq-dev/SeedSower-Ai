import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:seedsower_ai/core/constants/model_manifest.dart';
import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/core/router/app_router.dart';
import 'package:seedsower_ai/core/theme/app_theme.dart';
import 'package:seedsower_ai/core/utils/device_info_provider.dart';
import 'package:seedsower_ai/features/onboarding/data/model_download_state.dart';
import 'package:seedsower_ai/features/onboarding/presentation/providers/model_download_provider.dart';
import 'package:seedsower_ai/features/onboarding/presentation/widgets/download_progress_card.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Main download screen — shows progress for all 3 AI model downloads.
class ModelDownloadScreen extends ConsumerWidget {
  const ModelDownloadScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final downloadAsync = ref.watch(modelDownloadProvider);
    final manifestAsync = ref.watch(tierManifestProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.downloadTitle)),
      body: downloadAsync.when(
        loading: () => Center(child: Text(l10n.loading)),
        error: (error, _) => _ErrorBody(
          message: l10n.errorGeneric,
          onRetry: () => ref.invalidate(modelDownloadProvider),
        ),
        data: (downloadState) => manifestAsync.when(
          loading: () => Center(child: Text(l10n.loading)),
          error: (_, _) => _ErrorBody(
            message: l10n.errorGeneric,
            onRetry: () => ref.invalidate(tierManifestProvider),
          ),
          data: (manifest) => _DownloadBody(
            state: downloadState,
            manifest: manifest,
          ),
        ),
      ),
    );
  }
}

class _DownloadBody extends ConsumerWidget {
  const _DownloadBody({
    required this.state,
    required this.manifest,
  });

  final OverallDownloadState state;
  final TierManifest manifest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final models = manifest.modelsForDownload();
    final totalDownloadBytes =
        models.fold(0, (sum, m) => sum + m.downloadSizeBytes);

    // Auto-navigate when already complete or skipped (e.g. on relaunch).
    if (state.phase == DownloadPhase.complete ||
        state.phase == DownloadPhase.skipped) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(AppRoutes.home);
      });
    }

    // Find the SLM model to show (may be fallback)
    final slmModel = models.firstWhere((m) => m.type == AiModelType.slm);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Explanation text
              Text(
                l10n.downloadExplanation,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 8),
              // Storage info
              Text(
                l10n.storageRequired(
                  '${(totalDownloadBytes / (1024 * 1024)).toStringAsFixed(0)} MB',
                ),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 16),

              // Progress cards for each model
              DownloadProgressCard(
                modelType: AiModelType.ttsVi,
                modelName: manifest.ttsViModel.name,
                status: state.ttsViStatus,
              ),
              DownloadProgressCard(
                modelType: AiModelType.tts,
                modelName: manifest.ttsModel.name,
                status: state.ttsStatus,
              ),
              DownloadProgressCard(
                modelType: AiModelType.stt,
                modelName: manifest.sttModel.name,
                status: state.sttStatus,
              ),
              DownloadProgressCard(
                modelType: AiModelType.slm,
                modelName: slmModel.name,
                status: state.slmStatus,
              ),

              // Success message
              if (state.phase == DownloadPhase.complete) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.successGreen.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle,
                          color: AppColors.successGreen),
                      const SizedBox(width: 12),
                      Expanded(child: Text(l10n.downloadAllComplete)),
                    ],
                  ),
                ),
              ],

              // Error message
              if (state.phase == DownloadPhase.error) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.errorRed.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: AppColors.errorRed),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          switch (state.errorFailure) {
                            NoConnection() => l10n.noConnectionError,
                            InsufficientStorage(:final availableBytes, :final requiredBytes) =>
                              l10n.storageInsufficient(
                                '${((requiredBytes - availableBytes) / (1024 * 1024)).ceil()} MB',
                              ),
                            _ => l10n.errorGeneric,
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),

        // Bottom action buttons
        _ActionBar(phase: state.phase),
      ],
    );
  }
}

class _ActionBar extends ConsumerWidget {
  const _ActionBar({required this.phase});

  final DownloadPhase phase;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Primary button
            switch (phase) {
              DownloadPhase.notStarted => ElevatedButton(
                  onPressed: () => ref
                      .read(modelDownloadProvider.notifier)
                      .startDownload(),
                  child: Text(l10n.startDownload),
                ),
              DownloadPhase.checkingStorage ||
              DownloadPhase.checkingConnectivity =>
                ElevatedButton(
                  onPressed: null,
                  child: Text(l10n.loading),
                ),
              DownloadPhase.downloading => ElevatedButton(
                  onPressed: () =>
                      ref.read(modelDownloadProvider.notifier).cancel(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.earthBrown,
                  ),
                  child: Text(l10n.pauseDownload),
                ),
              DownloadPhase.paused => ElevatedButton(
                  onPressed: () => ref
                      .read(modelDownloadProvider.notifier)
                      .startDownload(),
                  child: Text(l10n.downloadContinue),
                ),
              DownloadPhase.complete => ElevatedButton(
                  onPressed: () => context.go(AppRoutes.home),
                  child: Text(l10n.downloadContinue),
                ),
              DownloadPhase.error => ElevatedButton(
                  onPressed: () =>
                      ref.read(modelDownloadProvider.notifier).retry(),
                  child: Text(l10n.retry),
                ),
              DownloadPhase.skipped => const SizedBox.shrink(),
            },

            // Skip button (shown when not downloading or complete)
            if (phase != DownloadPhase.complete &&
                phase != DownloadPhase.skipped &&
                phase != DownloadPhase.downloading) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => _showSkipDialog(context, ref),
                child: Text(l10n.skipDownload),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showSkipDialog(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.skipDownload),
        content: Text(l10n.skipDownloadConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.skipDownloadNo),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ref.read(modelDownloadProvider.notifier).skip();
            },
            child: Text(l10n.skipDownloadYes),
          ),
        ],
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.message, required this.onRetry});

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
