import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seedsower_ai/core/theme/app_theme.dart';
import 'package:seedsower_ai/features/conversation/presentation/providers/chat_provider.dart';
import 'package:seedsower_ai/features/memory/domain/models/student_memory.dart';
import 'package:seedsower_ai/features/memory/presentation/providers/memory_providers.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Sliding drawer showing the chat history (up to 20 sessions).
///
/// Tapping a session calls [ChatNotifier.loadSession] to restore that
/// conversation's messages. "New Chat" calls [ChatNotifier.newChat].
/// The ⋮ (more) button on each session tile opens rename/delete options.
class ChatHistoryDrawer extends ConsumerWidget {
  const ChatHistoryDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final viewState = ref.watch(chatProvider);
    final sessionsAsync = ref.watch(allSessionsProvider);

    Future<void> onSessionMore(SessionSummary session) async {
      final action = await showModalBottomSheet<_SessionAction>(
        context: context,
        builder: (_) => _SessionOptionsSheet(session: session, l10n: l10n),
      );
      if (action == null || !context.mounted) return;

      switch (action) {
        case _SessionAction.rename:
          if (!context.mounted) return;
          final newTitle = await _showRenameDialog(context, l10n, session);
          if (newTitle == null || !context.mounted) return;
          await ref
              .read(sessionSummaryDaoProvider)
              .updateTitle(session.id, newTitle);
          ref.invalidate(allSessionsProvider);

        case _SessionAction.delete:
          if (!context.mounted) return;
          final confirmed =
              await _showDeleteConfirmDialog(context, l10n, session);
          if (confirmed != true || !context.mounted) return;
          await ref
              .read(sessionSummaryDaoProvider)
              .deleteSession(session.id);
          ref.invalidate(allSessionsProvider);
          // If the deleted session was currently loaded, start fresh.
          if (viewState.activeSessionId == session.id) {
            ref.read(chatProvider.notifier).newChat();
          }
      }
    }

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _DrawerHeader(l10n: l10n),
            const Divider(height: 1),
            // New Chat button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: FilledButton.icon(
                icon: const Icon(Icons.add, size: 18),
                label: Text(l10n.chatNewSession),
                onPressed: () {
                  ref.read(chatProvider.notifier).newChat();
                  ref.invalidate(allSessionsProvider);
                  Navigator.of(context).pop();
                },
              ),
            ),
            const Divider(height: 1),
            // Session list
            Expanded(
              child: sessionsAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, s) => const SizedBox.shrink(),
                data: (sessions) {
                  if (sessions.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          l10n.chatHistoryEmpty,
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }
                  return _SessionList(
                    sessions: sessions,
                    activeSessionId: viewState.activeSessionId,
                    l10n: l10n,
                    onSessionTap: (id) {
                      ref.read(chatProvider.notifier).loadSession(id);
                      ref.invalidate(allSessionsProvider);
                      Navigator.of(context).pop();
                    },
                    onSessionMore: onSessionMore,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------
// Dialogs
// ------------------------------------------------------------------

Future<String?> _showRenameDialog(
  BuildContext context,
  AppLocalizations l10n,
  SessionSummary session,
) {
  final controller = TextEditingController(text: session.title ?? '');
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.chatSessionRenameTitle),
      content: TextField(
        controller: controller,
        autofocus: true,
        maxLength: 60,
        decoration: InputDecoration(hintText: l10n.chatSessionRenameHint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            final text = controller.text.trim();
            Navigator.of(ctx).pop(text.isEmpty ? null : text);
          },
          child: Text(l10n.save),
        ),
      ],
    ),
  );
}

Future<bool?> _showDeleteConfirmDialog(
  BuildContext context,
  AppLocalizations l10n,
  SessionSummary session,
) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.chatSessionDeleteTitle),
      content: Text(l10n.chatSessionDeleteMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(ctx).colorScheme.error,
          ),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(l10n.chatSessionDelete),
        ),
      ],
    ),
  );
}

// ------------------------------------------------------------------
// Enum for bottom sheet actions
// ------------------------------------------------------------------

enum _SessionAction { rename, delete }

// ------------------------------------------------------------------
// Bottom sheet for session options
// ------------------------------------------------------------------

class _SessionOptionsSheet extends StatelessWidget {
  const _SessionOptionsSheet({
    required this.session,
    required this.l10n,
  });

  final SessionSummary session;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: Text(l10n.chatSessionRename),
            onTap: () =>
                Navigator.of(context).pop(_SessionAction.rename),
          ),
          ListTile(
            leading: Icon(
              Icons.delete_outline,
              color: Theme.of(context).colorScheme.error,
            ),
            title: Text(
              l10n.chatSessionDelete,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            onTap: () =>
                Navigator.of(context).pop(_SessionAction.delete),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------
// Drawer header
// ------------------------------------------------------------------

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          const Icon(
            Icons.chat_bubble_outline,
            color: AppColors.primaryGreen,
            size: 24,
          ),
          const SizedBox(width: 12),
          Text(
            l10n.chatHistoryTitle,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------
// Session list with date grouping
// ------------------------------------------------------------------

class _SessionList extends StatelessWidget {
  const _SessionList({
    required this.sessions,
    required this.activeSessionId,
    required this.l10n,
    required this.onSessionTap,
    required this.onSessionMore,
  });

  final List<SessionSummary> sessions;
  final int? activeSessionId;
  final AppLocalizations l10n;
  final ValueChanged<int> onSessionTap;
  final ValueChanged<SessionSummary> onSessionMore;

  String _groupLabel(DateTime date, AppLocalizations l10n) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final d = DateTime(date.year, date.month, date.day);
    if (d == today) return l10n.chatHistoryToday;
    if (d == yesterday) return l10n.chatHistoryYesterday;
    return l10n.chatHistoryEarlier;
  }

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<SessionSummary>>{};
    final orderedKeys = <String>[];

    for (final s in sessions) {
      final label = _groupLabel(s.startedAt, l10n);
      if (!groups.containsKey(label)) {
        groups[label] = [];
        orderedKeys.add(label);
      }
      groups[label]!.add(s);
    }

    final items = <Widget>[];
    for (final key in orderedKeys) {
      items.add(_GroupHeader(label: key));
      for (final s in groups[key]!) {
        items.add(
          _SessionTile(
            session: s,
            isActive: s.id == activeSessionId,
            l10n: l10n,
            onTap: () => onSessionTap(s.id),
            onMorePressed: () => onSessionMore(s),
          ),
        );
      }
    }

    return ListView(
      padding: EdgeInsets.zero,
      children: items,
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({
    required this.session,
    required this.isActive,
    required this.l10n,
    required this.onTap,
    required this.onMorePressed,
  });

  final SessionSummary session;
  final bool isActive;
  final AppLocalizations l10n;
  final VoidCallback onTap;
  final VoidCallback onMorePressed;

  IconData _modeIcon(SessionMode mode) {
    return switch (mode) {
      SessionMode.freeChat => Icons.chat_bubble_outline,
      SessionMode.mission => Icons.flag_outlined,
      SessionMode.scan => Icons.document_scanner_outlined,
    };
  }

  String _modeLabel(SessionMode mode) {
    return switch (mode) {
      SessionMode.freeChat => l10n.memorySessionFreeChat,
      SessionMode.mission => l10n.memorySessionMission,
      SessionMode.scan => l10n.memorySessionScan,
    };
  }

  @override
  Widget build(BuildContext context) {
    // Prefer the saved title; fall back to mode + keywords.
    final titleText = session.title ??
        () {
          final modeLabel = _modeLabel(session.mode);
          final keywords = session.topicKeywords.isEmpty
              ? ''
              : ' — ${session.topicKeywords.join(", ")}';
          return '$modeLabel$keywords';
        }();
    final subtitle = l10n.memorySessionTurns(session.turnCount);

    return ListTile(
      dense: true,
      selected: isActive,
      selectedTileColor: AppColors.primaryGreen.withValues(alpha: 0.1),
      leading: Icon(
        _modeIcon(session.mode),
        size: 20,
        color: isActive ? AppColors.primaryGreen : null,
      ),
      title: Text(
        titleText,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: isActive
            ? const TextStyle(
                color: AppColors.primaryGreen,
                fontWeight: FontWeight.w600,
              )
            : null,
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodySmall,
      ),
      trailing: IconButton(
        icon: const Icon(Icons.more_vert, size: 20),
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
        onPressed: onMorePressed,
      ),
      onTap: onTap,
    );
  }
}
