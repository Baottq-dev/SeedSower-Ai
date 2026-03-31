import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:seedsower_ai/core/theme/app_theme.dart';
import 'package:seedsower_ai/features/ai_pipeline/presentation/providers/pipeline_providers.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_message.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_state.dart';
import 'package:seedsower_ai/features/conversation/presentation/providers/chat_provider.dart';
import 'package:seedsower_ai/features/conversation/presentation/widgets/chat_history_drawer.dart';
import 'package:seedsower_ai/features/conversation/presentation/widgets/chat_input_area.dart';
import 'package:seedsower_ai/features/conversation/presentation/widgets/message_bubble.dart';
import 'package:seedsower_ai/features/conversation/presentation/widgets/pipeline_status_bar.dart';
import 'package:seedsower_ai/features/conversation/presentation/widgets/typing_indicator.dart';
import 'package:seedsower_ai/features/memory/presentation/providers/memory_providers.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Main chat screen for English conversation practice.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _imagePicker = ImagePicker();

  Future<void> _pickAndSendImage() async {
    // Pre-claim the session BEFORE the picker opens. When the camera or gallery
    // app backgrounds Flutter and the app resumes, _autoRestoreLastSession()
    // would see _sessionHandle == null (new chat) and reload the previous
    // session, sending the photo there instead of the intended new chat.
    await ref.read(chatProvider.notifier).claimSession();
    if (!mounted) return;

    final l10n = AppLocalizations.of(context);
    // Show bottom sheet to choose camera or gallery.
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(l10n.takePhoto),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(l10n.chooseFromGallery),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    final xFile = await _imagePicker.pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (xFile == null) return;

    ref.read(chatProvider.notifier).sendImage(File(xFile.path));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewState = ref.watch(chatProvider);
    final slmLoading = ref.watch(slmLoadingProvider);

    // Show a gentle SnackBar when silence is detected after recording.
    ref.listen<ChatViewState>(chatProvider, (prev, next) {
      if (next.phase is ChatSilenceDetected &&
          prev?.phase is! ChatSilenceDetected) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              content: Text(l10n.noSpeechDetected),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 3),
            ),
          );
        // Transition back to ready after showing the SnackBar.
        ref.read(chatProvider.notifier).clearSilenceDetected();
      }
    });

    return Scaffold(
      backgroundColor: AppColors.creamBackground,
      appBar: AppBar(
        title: Text(l10n.homeTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: l10n.chatNewSession,
            onPressed: () {
              ref.read(chatProvider.notifier).newChat();
              ref.invalidate(allSessionsProvider);
            },
          ),
        ],
      ),
      drawer: const ChatHistoryDrawer(),
      body: Column(
        children: [
          // Warmup banner — shown while MainShell's preload is still loading
          // the SLM. Disables input via IgnorePointer below so the user can't
          // race the cold-start transition and trigger a StateError.
          if (slmLoading) _SlmWarmupBanner(message: l10n.slmWarmingUp),
          // Message list with farm-themed gradient background
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFFE8F5E9), // light sage green (top)
                    AppColors.creamBackground, // warm cream (bottom)
                  ],
                ),
              ),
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
          ),
          // Status bar
          PipelineStatusBar(phase: viewState.phase),
          // Input area — disabled while SLM is warming up so the user can't
          // invoke the pipeline mid-load.
          IgnorePointer(
            ignoring: slmLoading,
            child: Opacity(
              opacity: slmLoading ? 0.5 : 1.0,
              child: ChatInputArea(
                phase: viewState.phase,
                onSendText: (text) =>
                    ref.read(chatProvider.notifier).sendText(text),
                onMicStart: () =>
                    ref.read(chatProvider.notifier).startRecording(),
                onMicStop: () =>
                    ref.read(chatProvider.notifier).stopRecording(),
                onCameraPressed: _pickAndSendImage,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SlmWarmupBanner extends StatelessWidget {
  const _SlmWarmupBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppColors.primaryGreen.withValues(alpha: 0.12),
      child: Row(
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.primaryGreen,
                    fontWeight: FontWeight.w600,
                  ),
            ),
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
