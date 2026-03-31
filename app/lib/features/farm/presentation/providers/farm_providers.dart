import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seedsower_ai/core/di/providers.dart';
import 'package:seedsower_ai/features/farm/data/repositories/farm_repository.dart';
import 'package:seedsower_ai/features/farm/domain/models/farm_overview.dart';

final farmRepositoryProvider = Provider<FarmRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return FarmRepository(
    database: db,
    farmStateDao: db.farmStateDao,
    streakDao: db.streakDao,
    vocabularyDao: db.vocabularyDao,
  );
});

/// Farm overview, refreshable on demand.
final farmOverviewProvider = FutureProvider<FarmOverview>((ref) {
  final repo = ref.watch(farmRepositoryProvider);
  return repo.getOverview();
});

/// Count of words due for review today.
final wordsForReviewCountProvider = StreamProvider<int>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.vocabularyDao.watchWordsForReviewCount(DateTime.now());
});
