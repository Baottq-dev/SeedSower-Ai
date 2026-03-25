import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seedsower_ai/core/di/providers.dart';
import 'package:seedsower_ai/features/vocabulary/data/vocabulary_service.dart';

final vocabularyServiceProvider = Provider<VocabularyService>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return VocabularyService(vocabularyDao: db.vocabularyDao);
});
