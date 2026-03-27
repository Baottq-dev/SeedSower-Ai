import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seedsower_ai/database/app_database.dart';

void main() {
  group('StudentProfileDao', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async => db.close());

    test('getOrCreate creates default row on first call', () async {
      final profile = await db.studentProfileDao.getOrCreate();

      expect(profile.id, 1);
      expect(profile.displayName, isNull);
      expect(profile.cefrLevel, 'A1');
      expect(profile.interestsJson, '[]');
    });

    test('getOrCreate returns same row on second call', () async {
      final first = await db.studentProfileDao.getOrCreate();
      final second = await db.studentProfileDao.getOrCreate();

      expect(first.id, second.id);
      expect(first.createdAt, second.createdAt);
    });

    test('updateProfile persists level and interests JSON', () async {
      await db.studentProfileDao.updateProfile(
        cefrLevel: 'A2',
        interests: ['animals', 'football', 'food'],
      );

      final profile = await db.studentProfileDao.getOrCreate();
      expect(profile.cefrLevel, 'A2');
      expect(jsonDecode(profile.interestsJson), ['animals', 'football', 'food']);
    });

    test('updateProfile caps interests at 5 items', () async {
      await db.studentProfileDao.updateProfile(
        interests: ['a', 'b', 'c', 'd', 'e', 'f', 'g'],
      );

      final profile = await db.studentProfileDao.getOrCreate();
      expect((jsonDecode(profile.interestsJson) as List).length, 5);
    });

    test('updateProfile with displayName stores opt-in name', () async {
      await db.studentProfileDao.updateProfile(displayName: 'Minh');
      final profile = await db.studentProfileDao.getOrCreate();
      expect(profile.displayName, 'Minh');
    });

    test('clear removes the row', () async {
      await db.studentProfileDao.updateProfile(cefrLevel: 'B1');
      await db.studentProfileDao.clear();

      final rowExists = await (db.select(db.studentProfileTable)
            ..where((t) => t.id.equals(1)))
          .getSingleOrNull();
      expect(rowExists, isNull);
    });
  });
}
