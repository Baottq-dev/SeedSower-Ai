import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seedsower_ai/database/app_database.dart';

void main() {
  group('ErrorPatternDao', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async => db.close());

    test('recordError inserts a new category row on first occurrence',
        () async {
      await db.errorPatternDao.recordError(
        category: 'pastTense',
        exampleWrong: 'I goed home',
        exampleRight: 'I went home',
      );

      final rows = await db.errorPatternDao.topErrors();
      expect(rows, hasLength(1));
      expect(rows.first.category, 'pastTense');
      expect(rows.first.count, 1);
      expect(rows.first.exampleWrong, 'I goed home');
      expect(rows.first.exampleRight, 'I went home');
    });

    test('recordError increments count and updates example on repeat',
        () async {
      await db.errorPatternDao.recordError(
        category: 'pastTense',
        exampleWrong: 'I goed home',
        exampleRight: 'I went home',
      );
      await db.errorPatternDao.recordError(
        category: 'pastTense',
        exampleWrong: 'He buyed it',
        exampleRight: 'He bought it',
      );

      final rows = await db.errorPatternDao.topErrors();
      expect(rows, hasLength(1));
      expect(rows.first.count, 2);
      expect(rows.first.exampleWrong, 'He buyed it'); // most recent
    });

    test('topErrors orders by count desc then lastSeenAt desc', () async {
      await db.errorPatternDao.recordError(category: 'article');
      await db.errorPatternDao.recordError(category: 'article');
      await db.errorPatternDao.recordError(category: 'pastTense');
      await db.errorPatternDao.recordError(category: 'pastTense');
      await db.errorPatternDao.recordError(category: 'pastTense');
      await db.errorPatternDao.recordError(category: 'plural');

      final top = await db.errorPatternDao.topErrors(limit: 3);
      expect(top.map((r) => r.category).toList(),
          ['pastTense', 'article', 'plural']);
    });

    test('recordError truncates example longer than 80 chars', () async {
      final longString = 'a' * 200;
      await db.errorPatternDao.recordError(
        category: 'spelling',
        exampleWrong: longString,
      );

      final rows = await db.errorPatternDao.topErrors();
      expect(rows.first.exampleWrong, hasLength(80));
    });

    test('recordError stores null for empty or whitespace examples',
        () async {
      await db.errorPatternDao.recordError(
        category: 'other',
        exampleWrong: '   ',
        exampleRight: '',
      );
      final rows = await db.errorPatternDao.topErrors();
      expect(rows.first.exampleWrong, isNull);
      expect(rows.first.exampleRight, isNull);
    });

    test('clear removes all rows', () async {
      await db.errorPatternDao.recordError(category: 'article');
      await db.errorPatternDao.recordError(category: 'plural');
      await db.errorPatternDao.clear();

      final rows = await db.errorPatternDao.topErrors();
      expect(rows, isEmpty);
    });
  });
}
