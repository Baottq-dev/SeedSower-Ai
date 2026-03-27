import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seedsower_ai/database/app_database.dart';
import 'package:seedsower_ai/features/memory/data/memory_repository.dart';
import 'package:seedsower_ai/features/memory/domain/models/error_category.dart';
import 'package:seedsower_ai/features/memory/domain/models/student_memory.dart';

void main() {
  group('MemoryRepository', () {
    late AppDatabase db;
    late MemoryRepository repo;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      repo = MemoryRepository(
        profileDao: db.studentProfileDao,
        errorDao: db.errorPatternDao,
        sessionDao: db.sessionSummaryDao,
      );
    });

    tearDown(() async => db.close());

    test('load on first call returns empty memory', () async {
      final memory = await repo.load();
      expect(memory.isEmpty, isTrue);
      expect(memory.profile.cefrLevel, CefrLevel.a1);
      expect(memory.profile.displayName, isNull);
      expect(memory.topErrors, isEmpty);
      expect(memory.recentSessions, isEmpty);
    });

    test('updateProfile persists cefrLevel and interests', () async {
      await repo.updateProfile(
        cefrLevel: CefrLevel.a2,
        interests: ['animals', 'football'],
      );
      final memory = await repo.load();
      expect(memory.profile.cefrLevel, CefrLevel.a2);
      expect(memory.profile.interests, ['animals', 'football']);
    });

    test('recordError then load returns typed ErrorPattern', () async {
      await repo.recordError(
        ErrorCategory.pastTense,
        wrong: 'I goed',
        right: 'I went',
      );
      final memory = await repo.load();
      expect(memory.topErrors, hasLength(1));
      expect(memory.topErrors.first.category, ErrorCategory.pastTense);
      expect(memory.topErrors.first.count, 1);
      expect(memory.topErrors.first.exampleWrong, 'I goed');
    });

    test('startSession + endSession rolls up error count in range',
        () async {
      final handle = await repo.startSession(mode: SessionMode.freeChat);

      // Record two errors inside the session window.
      await repo.recordError(ErrorCategory.article);
      await repo.recordError(ErrorCategory.plural);

      await repo.endSession(
        handle,
        topicKeywords: ['market', 'food'],
        turnCount: 4,
      );

      final memory = await repo.load();
      expect(memory.recentSessions, hasLength(1));
      final session = memory.recentSessions.first;
      expect(session.mode, SessionMode.freeChat);
      expect(session.turnCount, 4);
      expect(session.topicKeywords, ['market', 'food']);
      expect(session.errorCount, 2);
    });

    test('clearAll wipes all three tables', () async {
      await repo.updateProfile(interests: ['a']);
      await repo.recordError(ErrorCategory.article);
      await repo.startSession(mode: SessionMode.freeChat);

      await repo.clearAll();

      final memory = await repo.load();
      expect(memory.isEmpty, isTrue);
    });

    test('isEmpty is false once any memory exists', () async {
      await repo.recordError(ErrorCategory.pronoun);
      final memory = await repo.load();
      expect(memory.isEmpty, isFalse);
    });
  });
}
