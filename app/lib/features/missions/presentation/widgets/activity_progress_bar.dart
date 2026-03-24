import 'package:flutter/material.dart';
import 'package:seedsower_ai/core/theme/app_theme.dart';

/// Shows activity progress as a horizontal bar with step indicators.
class ActivityProgressBar extends StatelessWidget {
  const ActivityProgressBar({
    super.key,
    required this.current,
    required this.total,
    this.onClose,
  });

  final int current;
  final int total;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final progress = total > 0 ? current / total : 0.0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 16, 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: onClose,
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: AppColors.primaryGreen.withAlpha(30),
                valueColor: const AlwaysStoppedAnimation(
                  AppColors.primaryGreen,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '$current/$total',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
