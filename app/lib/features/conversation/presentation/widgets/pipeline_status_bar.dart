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
    final l10n = AppLocalizations.of(context);

    final (text, icon, color) = switch (phase) {
      ChatRecording() => (
          l10n.recordingListening,
          Icons.mic,
          AppColors.errorRed,
        ),
      ChatTranscribing() => (
          l10n.recordingProcessing,
          Icons.hearing,
          AppColors.earthBrown,
        ),
      ChatThinking() => (
          l10n.sttModelLoading, // repurpose: "Đang suy nghĩ..."
          Icons.psychology,
          AppColors.primaryGreen,
        ),
      ChatSpeaking() => (
          l10n.sttModelReady, // repurpose: "Đang phát âm..."
          Icons.volume_up,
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
