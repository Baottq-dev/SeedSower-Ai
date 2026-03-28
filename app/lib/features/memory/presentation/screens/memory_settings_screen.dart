import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seedsower_ai/features/memory/domain/models/student_memory.dart';
import 'package:seedsower_ai/features/memory/presentation/providers/memory_providers.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Displays the student's long-term memory snapshot and allows editing the
/// display name and clearing all memory.
class MemorySettingsScreen extends ConsumerStatefulWidget {
  const MemorySettingsScreen({super.key});

  @override
  ConsumerState<MemorySettingsScreen> createState() =>
      _MemorySettingsScreenState();
}

class _MemorySettingsScreenState extends ConsumerState<MemorySettingsScreen> {
  final _nameController = TextEditingController();
  bool _nameLoaded = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final memoryAsync = ref.watch(studentMemoryProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.memorySettingsTitle)),
      body: memoryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(l10n.errorGeneric)),
        data: (memory) {
          // Seed name controller once after first load.
          if (!_nameLoaded) {
            _nameController.text = memory.profile.displayName ?? '';
            _nameLoaded = true;
          }
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              _buildProfileSection(l10n, memory),
              const Divider(),
              _buildErrorSection(l10n, memory),
              const Divider(),
              _buildSessionSection(l10n, memory),
              const Divider(),
              _buildClearButton(l10n),
            ],
          );
        },
      ),
    );
  }

  // ------------------------------------------------------------------
  // Profile
  // ------------------------------------------------------------------

  Widget _buildProfileSection(AppLocalizations l10n, StudentMemory memory) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            l10n.memoryProfileSection,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: l10n.memoryDisplayName,
              hintText: l10n.memoryDisplayNameHint,
              suffixIcon: IconButton(
                icon: const Icon(Icons.check),
                onPressed: _saveName,
              ),
            ),
            maxLength: 40,
            onSubmitted: (_) => _saveName(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            l10n.memoryPrivacyNote,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }

  Future<void> _saveName() async {
    final name = _nameController.text.trim();
    final repo = ref.read(memoryRepositoryProvider);
    await repo.updateProfile(
      displayName: name.isEmpty ? null : name,
    );
    ref.invalidate(studentMemoryProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).memorySaved),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  // ------------------------------------------------------------------
  // Errors
  // ------------------------------------------------------------------

  Widget _buildErrorSection(AppLocalizations l10n, StudentMemory memory) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            l10n.memoryErrorHistory,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        if (memory.topErrors.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(l10n.memoryErrorEmpty,
                style: Theme.of(context).textTheme.bodyMedium),
          )
        else
          ...memory.topErrors.map((err) => ListTile(
                dense: true,
                leading: const Icon(Icons.error_outline, size: 20),
                title: Text(
                  '${err.category.shortLabelVi} (x${err.count})',
                ),
                subtitle: err.exampleWrong != null
                    ? Text('${err.exampleWrong} → ${err.exampleRight ?? ""}')
                    : null,
              )),
      ],
    );
  }

  // ------------------------------------------------------------------
  // Sessions
  // ------------------------------------------------------------------

  Widget _buildSessionSection(AppLocalizations l10n, StudentMemory memory) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            l10n.memoryRecentSessions,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        if (memory.recentSessions.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(l10n.memorySessionEmpty,
                style: Theme.of(context).textTheme.bodyMedium),
          )
        else
          ...memory.recentSessions.map((s) {
            final modeLabel = switch (s.mode) {
              SessionMode.freeChat => l10n.memorySessionFreeChat,
              SessionMode.mission => l10n.memorySessionMission,
              SessionMode.scan => l10n.memorySessionScan,
            };
            final keywords =
                s.topicKeywords.isEmpty ? '' : ' — ${s.topicKeywords.join(", ")}';
            return ListTile(
              dense: true,
              leading: const Icon(Icons.history, size: 20),
              title: Text('$modeLabel$keywords'),
              subtitle: Text(l10n.memorySessionTurns(s.turnCount)),
            );
          }),
      ],
    );
  }

  // ------------------------------------------------------------------
  // Clear All
  // ------------------------------------------------------------------

  Widget _buildClearButton(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: OutlinedButton.icon(
        icon: const Icon(Icons.delete_forever),
        label: Text(l10n.memoryClearAll),
        style: OutlinedButton.styleFrom(
          foregroundColor: Theme.of(context).colorScheme.error,
        ),
        onPressed: () => _confirmClear(l10n),
      ),
    );
  }

  Future<void> _confirmClear(AppLocalizations l10n) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.memoryClearConfirmTitle),
        content: Text(l10n.memoryClearConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.memoryClearConfirmYes),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await ref.read(memoryRepositoryProvider).clearAll();
    ref.invalidate(studentMemoryProvider);
    _nameController.clear();
    _nameLoaded = false;

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.memoryClearSuccess)),
      );
    }
  }
}
