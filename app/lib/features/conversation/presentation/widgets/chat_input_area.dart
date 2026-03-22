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
  });

  final ChatPhase phase;
  final ValueChanged<String> onSendText;
  final VoidCallback onMicStart;
  final VoidCallback onMicStop;

  @override
  State<ChatInputArea> createState() => _ChatInputAreaState();
}

class _ChatInputAreaState extends State<ChatInputArea> {
  final _controller = TextEditingController();
  bool _isRecording = false;

  bool get _inputEnabled =>
      widget.phase is ChatReady || widget.phase is ChatIdle;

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

  void _handleMicPress() {
    if (!_inputEnabled) return;
    setState(() => _isRecording = true);
    widget.onMicStart();
  }

  void _handleMicRelease() {
    if (!_isRecording) return;
    setState(() => _isRecording = false);
    widget.onMicStop();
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
            // Mic button (hold to record)
            Semantics(
              button: true,
              label: l10n.tapAndHoldToRecord,
              child: GestureDetector(
                onLongPressStart: (_) => _handleMicPress(),
                onLongPressEnd: (_) => _handleMicRelease(),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _isRecording
                        ? AppColors.errorRed
                        : AppColors.primaryGreen,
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
            // Text field
            Expanded(
              child: TextField(
                controller: _controller,
                enabled: _inputEnabled,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _handleSend(),
                decoration: InputDecoration(
                  hintText: l10n.textInputFallback,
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
