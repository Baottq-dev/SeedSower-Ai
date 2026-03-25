import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seedsower_ai/core/theme/app_theme.dart';
import 'package:seedsower_ai/features/scan/domain/scan_state.dart';
import 'package:seedsower_ai/features/scan/presentation/providers/scan_provider.dart';
import 'package:seedsower_ai/features/scan/presentation/screens/scan_result_screen.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Scan to Learn — camera + OCR + SLM vocabulary extraction.
class ScanScreen extends ConsumerWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final phase = ref.watch(scanProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(l10n.scanTitle),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: switch (phase) {
        ScanInitializing() => const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        ScanReady() => _CameraView(
            controller: ref.read(scanProvider.notifier).camera.controller!,
            l10n: l10n,
            onCapture: () => ref.read(scanProvider.notifier).capture(),
          ),
        ScanProcessing() => _StatusOverlay(
            icon: Icons.document_scanner,
            message: l10n.scanProcessing,
          ),
        ScanNoText() => _StatusOverlay(
            icon: Icons.text_fields_outlined,
            message: l10n.scanNoText,
          ),
        ScanExtractingVocab() => _StatusOverlay(
            icon: Icons.auto_awesome,
            message: l10n.loading,
          ),
        ScanComplete() => ScanResultScreen(phase: phase),
        ScanError(:final message) => _ErrorView(
            message: message,
            onRetry: () => ref.invalidate(scanProvider),
          ),
      },
    );
  }
}

class _CameraView extends StatelessWidget {
  const _CameraView({
    required this.controller,
    required this.l10n,
    required this.onCapture,
  });

  final CameraController controller;
  final AppLocalizations l10n;
  final VoidCallback onCapture;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: CameraPreview(controller)),
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 48),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.scanInstructions,
                  style: const TextStyle(color: Colors.white, shadows: [
                    Shadow(blurRadius: 4),
                  ]),
                ),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: onCapture,
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                      color: Colors.white.withAlpha(40),
                    ),
                    child: const Icon(Icons.camera, color: Colors.white,
                        size: 36),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusOverlay extends StatelessWidget {
  const _StatusOverlay({required this.icon, required this.message});
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: Colors.white),
          const SizedBox(height: 16),
          Text(message,
              style: const TextStyle(color: Colors.white, fontSize: 16)),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(message,
              style: const TextStyle(color: Colors.white),
              textAlign: TextAlign.center),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
