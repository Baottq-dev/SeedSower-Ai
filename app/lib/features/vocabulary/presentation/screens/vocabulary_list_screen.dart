import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seedsower_ai/core/di/providers.dart';
import 'package:seedsower_ai/core/theme/app_theme.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Scrollable list of all words the student has learned, with next review date.
class VocabularyListScreen extends ConsumerWidget {
  const VocabularyListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final db = ref.watch(appDatabaseProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.vocabularyTitle)),
      body: StreamBuilder(
        stream: db.vocabularyDao.watchAllWords(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final words = snapshot.data!;
          if (words.isEmpty) {
            return Center(child: Text(l10n.vocabularyEmpty));
          }
          return ListView.separated(
            itemCount: words.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final word = words[index];
              final isDue = word.nextReviewAt.isBefore(DateTime.now());
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: isDue
                      ? AppColors.goldenHarvest.withAlpha(40)
                      : AppColors.primaryGreen.withAlpha(30),
                  child: Icon(
                    isDue ? Icons.wb_sunny : Icons.check,
                    color: isDue
                        ? AppColors.goldenHarvest
                        : AppColors.primaryGreen,
                    size: 20,
                  ),
                ),
                title: Text(
                  word.word,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(word.meaning),
                trailing: _NextReviewChip(nextReview: word.nextReviewAt),
              );
            },
          );
        },
      ),
    );
  }
}

class _NextReviewChip extends StatelessWidget {
  const _NextReviewChip({required this.nextReview});
  final DateTime nextReview;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final diff = nextReview.difference(now);
    final label = diff.isNegative
        ? 'Now'
        : diff.inDays == 0
            ? 'Today'
            : '${diff.inDays}d';

    return Chip(
      label: Text(label, style: const TextStyle(fontSize: 11)),
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      backgroundColor: diff.isNegative || diff.inDays == 0
          ? AppColors.goldenHarvest.withAlpha(40)
          : null,
    );
  }
}
