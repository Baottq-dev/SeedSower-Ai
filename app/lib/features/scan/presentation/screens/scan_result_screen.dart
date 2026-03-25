import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:seedsower_ai/features/scan/domain/scan_state.dart';
import 'package:seedsower_ai/features/scan/presentation/providers/scan_provider.dart';
import 'package:seedsower_ai/features/scan/presentation/widgets/scan_result_card.dart';
import 'package:seedsower_ai/features/vocabulary/presentation/providers/vocabulary_providers.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Shows the vocabulary extracted from the scanned image.
///
/// Students can save words to their vocabulary list or start an AI conversation
/// about the scanned content.
class ScanResultScreen extends ConsumerWidget {
  const ScanResultScreen({super.key, required this.phase});

  final ScanComplete phase;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.scanResultTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            ref.read(scanProvider.notifier).reset();
            context.pop();
          },
        ),
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '"${phase.rawText.length > 80 ? '${phase.rawText.substring(0, 80)}…' : phase.rawText}"',
              style: theme.textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (phase.vocabItems.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(child: Text(l10n.scanNoText)),
            )
          else
            ...phase.vocabItems.map((item) => ScanResultCard(item: item)),
          const SizedBox(height: 16),
        ],
      ),
      bottomNavigationBar: phase.vocabItems.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: ElevatedButton.icon(
                  onPressed: () => _saveAndGoBack(context, ref, l10n),
                  icon: const Icon(Icons.bookmark_add),
                  label: Text(l10n.scanLearnWords),
                ),
              ),
            ),
    );
  }

  Future<void> _saveAndGoBack(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final vocabService = ref.read(vocabularyServiceProvider);
    for (final item in phase.vocabItems) {
      await vocabService.learnWord(
        word: item.word,
        meaning: item.meaningVi.isNotEmpty ? item.meaningVi : item.meaning,
        exampleSentence: item.example.isNotEmpty ? item.example : null,
      );
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.scanLearnWords)),
      );
      ref.read(scanProvider.notifier).reset();
      context.pop();
    }
  }
}
