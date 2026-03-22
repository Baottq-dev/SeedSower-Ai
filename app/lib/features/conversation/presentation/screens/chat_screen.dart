import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seedsower_ai/core/theme/app_theme.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_message.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_state.dart';
import 'package:seedsower_ai/features/conversation/presentation/providers/chat_provider.dart';
import 'package:seedsower_ai/features/conversation/presentation/widgets/chat_input_area.dart';
import 'package:seedsower_ai/features/conversation/presentation/widgets/message_bubble.dart';
import 'package:seedsower_ai/features/conversation/presentation/widgets/pipeline_status_bar.dart';
import 'package:seedsower_ai/features/conversation/presentation/widgets/typing_indicator.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Main chat screen for English conversation practice.
class ChatScreen extends ConsumerWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final viewState = ref.watch(chatProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _confirmReset(
              context,
              ref.read(chatProvider.notifier),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Message list
          Expanded(
            child: viewState.messages.isEmpty
                ? _EmptyState(l10n: l10n)
                : _MessageList(
                    messages: viewState.messages,
                    partialResponse: viewState.partialAiResponse,
                    phase: viewState.phase,
                    onPlayAudio: (path) =>
                        ref.read(chatProvider.notifier).playAudio(path),
                  ),
          ),
          // Status bar
          PipelineStatusBar(phase: viewState.phase),
          // Input area
          ChatInputArea(
            phase: viewState.phase,
            onSendText: (text) =>
                ref.read(chatProvider.notifier).sendText(text),
            onMicStart: () => ref.read(chatProvider.notifier).startRecording(),
            onMicStop: () => ref.read(chatProvider.notifier).stopRecording(),
          ),
        ],
      ),
    );
  }

  void _confirmReset(BuildContext context, ChatNotifier notifier) {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.resetTitle),
        content: Text(l10n.resetConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              notifier.resetConversation();
              Navigator.pop(context);
            },
            child: Text(l10n.reset),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.l10n});
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: 64,
              color: AppColors.primaryGreen.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.homeTitle,
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.textInputFallback,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageList extends StatelessWidget {
  const _MessageList({
    required this.messages,
    required this.partialResponse,
    required this.phase,
    required this.onPlayAudio,
  });

  final List<ChatMessage> messages;
  final String? partialResponse;
  final ChatPhase phase;
  final ValueChanged<String> onPlayAudio;

  @override
  Widget build(BuildContext context) {
    // Total items = messages + optional partial response + optional typing indicator
    final hasPartial = partialResponse != null && partialResponse!.isNotEmpty;
    final showTyping = phase is ChatThinking && !hasPartial;
    final itemCount =
        messages.length + (hasPartial ? 1 : 0) + (showTyping ? 1 : 0);

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      reverse: true,
      itemCount: itemCount,
      itemBuilder: (context, index) {
        // Reversed: index 0 = bottom (newest)
        final reversedIndex = itemCount - 1 - index;

        if (reversedIndex < messages.length) {
          final message = messages[reversedIndex];
          return MessageBubble(
            message: message,
            onPlayAudio: message is AiMessage && message.audioPath != null
                ? () => onPlayAudio(message.audioPath!)
                : null,
          );
        }

        if (hasPartial && reversedIndex == messages.length) {
          return MessageBubble(
            message: AiMessage(
              id: 'partial',
              text: partialResponse!,
              timestamp: DateTime.now(),
              isStreaming: true,
            ),
          );
        }

        // Typing indicator
        return const TypingIndicator();
      },
    );
  }
}
