import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seedsower_ai/core/di/providers.dart';
import 'package:seedsower_ai/database/app_database.dart';
import 'package:seedsower_ai/features/memory/domain/models/error_category.dart';
import 'package:seedsower_ai/features/missions/presentation/providers/mission_play_provider.dart';

void main() {
  group('MissionPlayNotifier.recordMistake', () {
    late AppDatabase db;
    late ProviderContainer container;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
        ],
      );
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test('records error with known category key', () async {
      final notifier = container.read(missionPlayProvider.notifier);
      notifier.recordMistake(
        categoryKey: 'wordOrder',
        wrong: 'This is my room',
      );

      // Give the unawaited future time to complete.
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final errors = await db.errorPatternDao.topErrors();
      expect(errors, hasLength(1));
      expect(errors.first.category, ErrorCategory.wordOrder.storageKey);
      expect(errors.first.count, 1);
      expect(errors.first.exampleWrong, 'This is my room');
    });

    test('records error with unknown category key as other', () async {
      final notifier = container.read(missionPlayProvider.notifier);
      notifier.recordMistake(
        categoryKey: 'futureUnknownType',
        wrong: 'test',
      );

      await Future<void>.delayed(const Duration(milliseconds: 50));

      final errors = await db.errorPatternDao.topErrors();
      expect(errors, hasLength(1));
      expect(errors.first.category, ErrorCategory.other.storageKey);
    });

    test('null categoryKey is a no-op', () async {
      final notifier = container.read(missionPlayProvider.notifier);
      notifier.recordMistake(categoryKey: null, wrong: 'test');

      await Future<void>.delayed(const Duration(milliseconds: 50));

      final errors = await db.errorPatternDao.topErrors();
      expect(errors, isEmpty);
    });

    test('multiple mistakes increment count', () async {
      final notifier = container.read(missionPlayProvider.notifier);
      notifier.recordMistake(categoryKey: 'wordOrder', wrong: 'mistake 1');
      // Wait for the first unawaited write to finish before firing the second,
      // otherwise both race to INSERT and the UNIQUE constraint fires.
      await Future<void>.delayed(const Duration(milliseconds: 100));

      notifier.recordMistake(categoryKey: 'wordOrder', wrong: 'mistake 2');
      await Future<void>.delayed(const Duration(milliseconds: 100));

      final errors = await db.errorPatternDao.topErrors();
      expect(errors, hasLength(1));
      expect(errors.first.count, 2);
      // Latest example should be stored.
      expect(errors.first.exampleWrong, 'mistake 2');
    });
  });
}
