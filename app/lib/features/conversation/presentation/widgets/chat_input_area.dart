import 'package:flutter/material.dart';
import 'package:seedsower_ai/core/theme/app_theme.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_state.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Bottom input area with text field, mic button, and send button.
class ChatInputArea extends StatefulWidget {
  const ChatInputArea({
    super.key,
    required this.phase,
    required this.onSendText,
    required this.onMicStart,
    required this.onMicStop,
    this.onCameraPressed,
  });

  final ChatPhase phase;
  final ValueChanged<String> onSendText;
  final VoidCallback onMicStart;
  final VoidCallback onMicStop;
  final VoidCallback? onCameraPressed;

  @override
  State<ChatInputArea> createState() => _ChatInputAreaState();
}

class _ChatInputAreaState extends State<ChatInputArea> {
  final _controller = TextEditingController();

  /// Derived from the provider phase — no local state needed.
  bool get _isRecording => widget.phase is ChatRecording;

  bool get _inputEnabled =>
      widget.phase is ChatReady ||
      widget.phase is ChatIdle ||
      widget.phase is ChatError ||
      widget.phase is ChatSilenceDetected;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleSend() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSendText(text);
    _controller.clear();
  }

  /// Tap once → start recording. Tap again → stop recording.
  void _handleMicTap() {
    if (_isRecording) {
      widget.onMicStop();
    } else if (_inputEnabled) {
      widget.onMicStart();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Mic button — tap to start, tap again to stop.
            Semantics(
              button: true,
              label: _isRecording ? l10n.stopRecording : l10n.tapAndHoldToRecord,
              child: InkWell(
                onTap: _handleMicTap,
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _isRecording
                        ? AppColors.errorRed
                        : (_inputEnabled
                            ? AppColors.primaryGreen
                            : Colors.grey.shade400),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isRecording ? Icons.stop : Icons.mic,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Text field — shows a hint while recording.
            Expanded(
              child: TextField(
                controller: _controller,
                enabled: _inputEnabled,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _handleSend(),
                style: const TextStyle(color: Colors.black87),
                decoration: InputDecoration(
                  hintText: _isRecording
                      ? l10n.recordingInProgress
                      : l10n.typeMessage,
                  hintStyle: const TextStyle(color: Colors.black38),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Camera button
            IconButton(
              onPressed: _inputEnabled ? widget.onCameraPressed : null,
              icon: const Icon(Icons.camera_alt),
              color: AppColors.earthBrown,
            ),
            // Send button
            IconButton(
              onPressed: _inputEnabled ? _handleSend : null,
              icon: const Icon(Icons.send),
              color: AppColors.primaryGreen,
            ),
          ],
        ),
      ),
    );
  }
}
