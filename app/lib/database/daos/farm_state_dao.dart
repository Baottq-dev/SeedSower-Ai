import 'package:drift/drift.dart';
import 'package:seedsower_ai/database/app_database.dart';
import 'package:seedsower_ai/database/tables/farm_state_table.dart';
import 'package:seedsower_ai/database/tables/coin_transaction_table.dart';

part 'farm_state_dao.g.dart';

@DriftAccessor(tables: [FarmStateTable, CoinTransactionTable])
class FarmStateDao extends DatabaseAccessor<AppDatabase>
    with _$FarmStateDaoMixin {
  FarmStateDao(super.db);

  /// Get the singleton farm state row, creating it if it doesn't exist.
  Future<FarmStateTableData> getOrCreate() async {
    final existing = await (select(farmStateTable)
          ..where((t) => t.id.equals(1)))
        .getSingleOrNull();
    if (existing != null) return existing;

    await into(farmStateTable).insert(
      FarmStateTableCompanion.insert(),
    );
    return (select(farmStateTable)..where((t) => t.id.equals(1)))
        .getSingle();
  }

  /// Add or subtract coins and log the transaction.
  Future<void> updateCoins(int delta, String reason, {String? referenceId}) {
    return transaction(() async {
      final current = await getOrCreate();
      await (update(farmStateTable)..where((t) => t.id.equals(1))).write(
        FarmStateTableCompanion(
          totalCoins: Value(current.totalCoins + delta),
        ),
      );
      await into(coinTransactionTable).insert(
        CoinTransactionTableCompanion.insert(
          amount: delta,
          reason: reason,
          referenceId: Value(referenceId),
          createdAt: DateTime.now(),
        ),
      );
    });
  }

  /// Update the current streak value.
  Future<void> updateStreak(int newStreak) async {
    final current = await getOrCreate();
    final longest =
        newStreak > current.longestStreak ? newStreak : current.longestStreak;
    await (update(farmStateTable)..where((t) => t.id.equals(1))).write(
      FarmStateTableCompanion(
        currentStreak: Value(newStreak),
        longestStreak: Value(longest),
        lastActiveDate: Value(DateTime.now()),
      ),
    );
  }

  /// Increment aggregate counters after activity.
  Future<void> recordActivity({
    int missions = 0,
    int words = 0,
  }) async {
    final current = await getOrCreate();
    await (update(farmStateTable)..where((t) => t.id.equals(1))).write(
      FarmStateTableCompanion(
        totalMissionsCompleted:
            Value(current.totalMissionsCompleted + missions),
        totalWordsLearned: Value(current.totalWordsLearned + words),
        lastActiveDate: Value(DateTime.now()),
      ),
    );
  }

  /// Update the farm level.
  Future<void> updateLevel(int level) {
    return (update(farmStateTable)..where((t) => t.id.equals(1))).write(
      FarmStateTableCompanion(
        farmLevel: Value(level),
      ),
    );
  }

  /// Watch the farm state for real-time UI updates.
  Stream<FarmStateTableData> watchFarmState() {
    return (select(farmStateTable)..where((t) => t.id.equals(1)))
        .watchSingle();
  }

  /// Get recent coin transactions.
  Future<List<CoinTransactionTableData>> getRecentTransactions(
      {int limit = 50}) {
    return (select(coinTransactionTable)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit))
        .get();
  }
}
