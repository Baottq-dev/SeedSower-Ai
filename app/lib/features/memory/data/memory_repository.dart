import 'dart:convert';

import 'package:seedsower_ai/database/app_database.dart';
import 'package:seedsower_ai/database/daos/error_pattern_dao.dart';
import 'package:seedsower_ai/database/daos/session_summary_dao.dart';
import 'package:seedsower_ai/database/daos/student_profile_dao.dart';
import 'package:seedsower_ai/features/memory/domain/models/error_category.dart';
import 'package:seedsower_ai/features/memory/domain/models/student_memory.dart';

/// Handle for an in-progress session. Opaque to callers; they just keep
/// it around until the session ends.
class SessionHandle {
  const SessionHandle({required this.id, required this.startedAt});

  final int id;
  final DateTime startedAt;
}

/// Facade over the 3 memory DAOs that exposes domain-typed operations
/// instead of raw Drift rows.
///
/// This is the ONLY class application code should touch to read or write
/// long-term memory — the DAOs are implementation detail.
class MemoryRepository {
  MemoryRepository({
    required StudentProfileDao profileDao,
    required ErrorPatternDao errorDao,
    required SessionSummaryDao sessionDao,
  })  : _profileDao = profileDao,
        _errorDao = errorDao,
        _sessionDao = sessionDao;

  final StudentProfileDao _profileDao;
  final ErrorPatternDao _errorDao;
  final SessionSummaryDao _sessionDao;

  /// Loads the full memory view: profile + top errors + recent sessions.
  Future<StudentMemory> load() async {
    final profileRow = await _profileDao.getOrCreate();
    final errorRows = await _errorDao.topErrors();
    final sessionRows = await _sessionDao.recentSessions();

    return StudentMemory(
      profile: _profileFromRow(profileRow),
      topErrors: errorRows.map(_errorFromRow).toList(growable: false),
      recentSessions:
          sessionRows.map(_sessionFromRow).toList(growable: false),
    );
  }

  // ---------------------------------------------------------------------
  // Profile
  // ---------------------------------------------------------------------

  Future<void> updateProfile({
    String? displayName,
    CefrLevel? cefrLevel,
    List<String>? interests,
  }) {
    return _profileDao.updateProfile(
      displayName: displayName,
      cefrLevel: cefrLevel?.code,
      interests: interests,
    );
  }

  // ---------------------------------------------------------------------
  // Errors
  // ---------------------------------------------------------------------

  Future<void> recordError(
    ErrorCategory category, {
    String? wrong,
    String? right,
  }) {
    return _errorDao.recordError(
      category: category.storageKey,
      exampleWrong: wrong,
      exampleRight: right,
    );
  }

  // ---------------------------------------------------------------------
  // Sessions
  // ---------------------------------------------------------------------

  Future<SessionHandle> startSession({
    required SessionMode mode,
    String? missionId,
  }) async {
    final startedAt = DateTime.now();
    final id = await _sessionDao.startSession(
      mode: mode.storageKey,
      missionId: missionId,
    );
    return SessionHandle(id: id, startedAt: startedAt);
  }

  Future<void> endSession(
    SessionHandle handle, {
    required List<String> topicKeywords,
    required int turnCount,
  }) async {
    final errorCount = await _errorDao.countInRange(
      start: handle.startedAt,
      end: DateTime.now(),
    );
    await _sessionDao.endSession(
      sessionId: handle.id,
      topicKeywords: topicKeywords,
      turnCount: turnCount,
      errorCountTotal: errorCount,
    );
  }

  // ---------------------------------------------------------------------
  // Parental / privacy reset
  // ---------------------------------------------------------------------

  Future<void> clearAll() async {
    await _profileDao.clear();
    await _errorDao.clear();
    await _sessionDao.clear();
  }

  // ---------------------------------------------------------------------
  // Row → domain mappers
  // ---------------------------------------------------------------------

  StudentProfile _profileFromRow(StudentProfileTableData row) {
    final interests = (jsonDecode(row.interestsJson) as List<dynamic>)
        .whereType<String>()
        .toList(growable: false);
    return StudentProfile(
      displayName: row.displayName,
      cefrLevel: CefrLevelX.fromCode(row.cefrLevel),
      interests: interests,
    );
  }

  ErrorPattern _errorFromRow(ErrorPatternTableData row) {
    return ErrorPattern(
      category: ErrorCategory.fromStorageKey(row.category),
      count: row.count,
      exampleWrong: row.exampleWrong,
      exampleRight: row.exampleRight,
    );
  }

  SessionSummary _sessionFromRow(SessionSummaryTableData row) {
    final keywords = (jsonDecode(row.topicKeywordsJson) as List<dynamic>)
        .whereType<String>()
        .toList(growable: false);
    return SessionSummary(
      id: row.id,
      startedAt: row.startedAt,
      mode: SessionModeX.fromStorageKey(row.mode),
      missionId: row.missionId,
      topicKeywords: keywords,
      turnCount: row.turnCount,
      errorCount: row.errorCountTotal,
      title: row.title,
    );
  }
}
