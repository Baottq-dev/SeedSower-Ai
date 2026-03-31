import 'dart:io';

import 'package:flutter/material.dart';
import 'package:seedsower_ai/core/theme/app_theme.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_message.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Chat bubble for a single [ChatMessage].
///
/// Student messages are right-aligned with green background.
/// AI messages are left-aligned with blue background.
/// System messages are centered with grey background.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    this.onPlayAudio,
  });

  final ChatMessage message;
  final VoidCallback? onPlayAudio;

  @override
  Widget build(BuildContext context) {
    return switch (message) {
      final StudentMessage m => _StudentBubble(message: m),
      final AiMessage m => _AiBubble(message: m, onPlayAudio: onPlayAudio),
      final SystemMessage m => _SystemBubble(message: m),
    };
  }
}

class _StudentBubble extends StatelessWidget {
  const _StudentBubble({required this.message});
  final StudentMessage message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints:
            BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.75),
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
        decoration: const BoxDecoration(
          color: AppColors.studentBubble,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(4),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (message.imagePath != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(message.imagePath!),
                  width: 200,
                  height: 150,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox(
                    width: 200,
                    height: 80,
                    child: Center(
                      child: Icon(Icons.broken_image, color: Colors.black38),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
            ],
            if (message.transcription != null) ...[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.mic, size: 14, color: Colors.black45),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      '${l10n.aiHeard} "${message.transcription}"',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.black45,
                            fontStyle: FontStyle.italic,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
            ],
            if (message.text.isNotEmpty)
              Text(
                message.text,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.black87,
                    ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AiBubble extends StatelessWidget {
  const _AiBubble({required this.message, this.onPlayAudio});
  final AiMessage message;
  final VoidCallback? onPlayAudio;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final displayText = message.isFiltered ? l10n.filteredFallback : message.text;

    // Split text into main content and 💡 pronunciation hints.
    final parts = _splitHints(displayText);

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        constraints:
            BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.75),
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
        decoration: const BoxDecoration(
          color: AppColors.aiBubble,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              parts.mainText,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.black87,
                  ),
            ),
            if (parts.hints.isNotEmpty) ...[
              const SizedBox(height: 8),
              for (final hint in parts.hints)
                _PronunciationHintBox(hint: hint),
            ],
            if (message.audioPath != null) ...[
              const SizedBox(height: 6),
              Semantics(
                button: true,
                label: l10n.playAudio,
                child: InkWell(
                  onTap: onPlayAudio,
                  borderRadius: BorderRadius.circular(4),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.play_circle_outline,
                          size: 20,
                          color: AppColors.primaryGreen,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l10n.playAudio,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.primaryGreen,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Splits AI response text into main content and 💡 hint lines.
  static _SplitResult _splitHints(String text) {
    final lines = text.split('\n');
    final mainLines = <String>[];
    final hints = <String>[];

    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.startsWith('\u{1F4A1}')) {
        // Remove the 💡 prefix and surrounding whitespace.
        hints.add(trimmed.substring(2).trim());
      } else {
        mainLines.add(line);
      }
    }

    return _SplitResult(
      mainText: mainLines.join('\n').trim(),
      hints: hints,
    );
  }
}

class _SplitResult {
  const _SplitResult({required this.mainText, required this.hints});
  final String mainText;
  final List<String> hints;
}

class _PronunciationHintBox extends StatelessWidget {
  const _PronunciationHintBox({required this.hint});
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9C4), // light yellow
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFFE082), width: 0.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('\u{1F4A1}', style: TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              hint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.brown.shade700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SystemBubble extends StatelessWidget {
  const _SystemBubble({required this.message});
  final SystemMessage message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = message.kind == SystemMessageKind.injectionBlocked
        ? l10n.injectionBlocked
        : message.text;
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
