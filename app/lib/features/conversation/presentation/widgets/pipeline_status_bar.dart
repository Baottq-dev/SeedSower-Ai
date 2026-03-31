import 'dart:async';

import 'package:flutter/material.dart';
import 'package:seedsower_ai/core/theme/app_theme.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_state.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Compact status bar showing the current pipeline phase.
///
/// Hidden when the chat is ready for input (no active processing).
class PipelineStatusBar extends StatelessWidget {
  const PipelineStatusBar({super.key, required this.phase});

  final ChatPhase phase;

  @override
  Widget build(BuildContext context) {
    // Recording gets its own animated widget with a live timer.
    if (phase is ChatRecording) {
      return _RecordingBar(startedAt: (phase as ChatRecording).startedAt);
    }

    final l10n = AppLocalizations.of(context);

    final (text, icon, color) = switch (phase) {
      ChatTranscribing() => (
          l10n.recordingProcessing,
          Icons.hearing,
          AppColors.earthBrown,
        ),
      ChatThinking() => (
          l10n.aiThinking,
          Icons.psychology,
          AppColors.primaryGreen,
        ),
      ChatSpeaking() => (
          l10n.aiSpeaking,
          Icons.volume_up,
          AppColors.primaryGreen,
        ),
      ChatProcessingVision() => (
          l10n.analyzingPhoto,
          Icons.image_search,
          AppColors.primaryGreen,
        ),
      ChatError(:final failure) => (
          failure.message,
          Icons.error_outline,
          AppColors.errorRed,
        ),
      _ => (null, null, null),
    };

    if (text == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      color: color!.withValues(alpha: 0.1),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: phase is ChatError
                ? Icon(icon, size: 16, color: color)
                : CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(color),
                  ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w500,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Animated recording bar with a pulsing dot and elapsed timer.
class _RecordingBar extends StatefulWidget {
  const _RecordingBar({required this.startedAt});
  final DateTime startedAt;

  @override
  State<_RecordingBar> createState() => _RecordingBarState();
}

class _RecordingBarState extends State<_RecordingBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  Timer? _timer;
  Duration _elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _elapsed = DateTime.now().difference(widget.startedAt);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _elapsed = DateTime.now().difference(widget.startedAt);
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      color: AppColors.errorRed.withValues(alpha: 0.1),
      child: Row(
        children: [
          // Pulsing red dot
          FadeTransition(
            opacity: _pulseController.drive(
              Tween(begin: 0.3, end: 1.0),
            ),
            child: Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: AppColors.errorRed,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.recordingListening,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.errorRed,
                    fontWeight: FontWeight.w500,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Elapsed timer
          Text(
            _formatDuration(_elapsed),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.errorRed,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
          ),
        ],
      ),
    );
  }
}
