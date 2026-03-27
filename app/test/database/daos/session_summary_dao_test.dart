import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seedsower_ai/database/app_database.dart';
import 'package:seedsower_ai/database/daos/session_summary_dao.dart';

void main() {
  group('SessionSummaryDao', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async => db.close());

    test('startSession creates row with startedAt set and endedAt null',
        () async {
      final id = await db.sessionSummaryDao
          .startSession(mode: 'freeChat');

      final rows = await db.sessionSummaryDao.recentSessions();
      expect(rows, hasLength(1));
      expect(rows.first.id, id);
      expect(rows.first.mode, 'freeChat');
      expect(rows.first.endedAt, isNull);
      expect(rows.first.missionId, isNull);
    });

    test('endSession stores keywords, counts, and endedAt', () async {
      final id = await db.sessionSummaryDao.startSession(
        mode: 'mission',
        missionId: 'a1-u1-m1',
      );

      await db.sessionSummaryDao.endSession(
        sessionId: id,
        topicKeywords: ['animals', 'market', 'price'],
        turnCount: 8,
        errorCountTotal: 3,
      );

      final rows = await db.sessionSummaryDao.recentSessions();
      final row = rows.first;
      expect(row.endedAt, isNotNull);
      expect(row.turnCount, 8);
      expect(row.errorCountTotal, 3);
      expect(jsonDecode(row.topicKeywordsJson),
          ['animals', 'market', 'price']);
      expect(row.missionId, 'a1-u1-m1');
    });

    test('endSession caps topic keywords at 5', () async {
      final id = await db.sessionSummaryDao.startSession(mode: 'freeChat');
      await db.sessionSummaryDao.endSession(
        sessionId: id,
        topicKeywords: ['a', 'b', 'c', 'd', 'e', 'f', 'g'],
        turnCount: 1,
        errorCountTotal: 0,
      );
      final rows = await db.sessionSummaryDao.recentSessions();
      expect((jsonDecode(rows.first.topicKeywordsJson) as List).length, 5);
    });

    test('recentSessions orders by startedAt desc', () async {
      final first = await db.sessionSummaryDao.startSession(mode: 'freeChat');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      final second = await db.sessionSummaryDao.startSession(mode: 'mission');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      final third = await db.sessionSummaryDao.startSession(mode: 'scan');

      final rows = await db.sessionSummaryDao.recentSessions(limit: 3);
      expect(rows.map((r) => r.id).toList(), [third, second, first]);
    });

    test('trims to maxRows after insert', () async {
      // Insert 25 sessions (5 over the cap of 20).
      for (var i = 0; i < 25; i++) {
        await db.sessionSummaryDao.startSession(mode: 'freeChat');
        await Future<void>.delayed(const Duration(milliseconds: 1));
      }

      final all = await db.sessionSummaryDao.recentSessions(limit: 100);
      expect(all, hasLength(SessionSummaryDao.maxRows));
    });

    test('clear removes all rows', () async {
      await db.sessionSummaryDao.startSession(mode: 'freeChat');
      await db.sessionSummaryDao.startSession(mode: 'mission');
      await db.sessionSummaryDao.clear();

      final rows = await db.sessionSummaryDao.recentSessions();
      expect(rows, isEmpty);
    });
  });
}
