import 'package:flutter/material.dart';
import 'package:seedsower_ai/core/theme/app_theme.dart';

/// Placeholder screen for the Scan-to-Learn feature.
///
/// Phase 1: UI scaffold with camera permission + result display.
/// Phase 2: MLKit OCR + MediaPipe Object Detection integration.
/// Phase 3: Gemma 3n E4B on-device multimodal.
class ScanScreen extends StatelessWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Scan to Learn')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withAlpha(25),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.camera_alt,
                  size: 56,
                  color: AppColors.primaryGreen,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Scan to Learn',
                style: theme.textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Point your camera at anything — a word, a sign, an object — '
                'and start learning about it in English.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: null, // TODO: integrate camera + ML in Phase 2
                icon: const Icon(Icons.camera),
                label: const Text('Open Camera'),
              ),
              const SizedBox(height: 8),
              Text(
                'Coming in the next update',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
