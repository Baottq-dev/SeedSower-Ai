import 'package:seedsower_ai/features/memory/domain/models/error_category.dart';

/// Stable set of CEFR levels the app tracks. Stored as two-letter codes.
enum CefrLevel { a1, a2, b1, b2 }

extension CefrLevelX on CefrLevel {
  String get code {
    switch (this) {
      case CefrLevel.a1:
        return 'A1';
      case CefrLevel.a2:
        return 'A2';
      case CefrLevel.b1:
        return 'B1';
      case CefrLevel.b2:
        return 'B2';
    }
  }

  static CefrLevel fromCode(String code) {
    switch (code.toUpperCase()) {
      case 'A1':
        return CefrLevel.a1;
      case 'A2':
        return CefrLevel.a2;
      case 'B1':
        return CefrLevel.b1;
      case 'B2':
        return CefrLevel.b2;
      default:
        return CefrLevel.a1;
    }
  }
}

/// Immutable student profile snapshot (singleton in DB).
class StudentProfile {
  const StudentProfile({
    this.displayName,
    this.cefrLevel = CefrLevel.a1,
    this.interests = const [],
  });

  /// Opt-in display name. Null unless the student explicitly provides it
  /// via the privacy dialog.
  final String? displayName;

  final CefrLevel cefrLevel;

  /// Up to 5 short interest keywords (e.g. "animals", "football").
  final List<String> interests;

  static const empty = StudentProfile();
}

/// Snapshot of a single error category row.
class ErrorPattern {
  const ErrorPattern({
    required this.category,
    required this.count,
    this.exampleWrong,
    this.exampleRight,
  });

  final ErrorCategory category;
  final int count;
  final String? exampleWrong;
  final String? exampleRight;
}

/// The mode a session was run in.
enum SessionMode { freeChat, mission, scan }

extension SessionModeX on SessionMode {
  String get storageKey => name;

  static SessionMode fromStorageKey(String key) {
    for (final value in SessionMode.values) {
      if (value.name == key) return value;
    }
    return SessionMode.freeChat;
  }
}

/// Compact snapshot of a past session — just enough to remind the SLM
/// what the student was doing.
class SessionSummary {
  const SessionSummary({
    required this.id,
    required this.startedAt,
    required this.mode,
    this.missionId,
    this.topicKeywords = const [],
    this.turnCount = 0,
    this.errorCount = 0,
    this.title,
  });

  /// Database row id — used by the chat history drawer to load messages.
  final int id;
  final DateTime startedAt;
  final SessionMode mode;
  final String? missionId;
  final List<String> topicKeywords;
  final int turnCount;
  final int errorCount;

  /// Human-readable title. Auto-generated from the first student message;
  /// can be renamed by the user.
  final String? title;
}

/// The full long-term memory view assembled from the 3 memory tables.
///
/// [MemoryInjector] consumes this to build the `[STUDENT MEMORY]` block.
/// When [isEmpty] is true, the injector leaves the base system prompt
/// untouched so the app stays backward-compatible with first-launch users.
class StudentMemory {
  const StudentMemory({
    required this.profile,
    required this.topErrors,
    required this.recentSessions,
  });

  final StudentProfile profile;

  /// Top ≤3 error categories ordered by count desc.
  final List<ErrorPattern> topErrors;

  /// Up to 3 most recent sessions, newest first.
  final List<SessionSummary> recentSessions;

  /// True when there is nothing memory-worthy yet — an empty profile with
  /// no errors recorded and no prior sessions.
  bool get isEmpty =>
      profile.displayName == null &&
      profile.interests.isEmpty &&
      topErrors.isEmpty &&
      recentSessions.isEmpty;

  static const empty = StudentMemory(
    profile: StudentProfile.empty,
    topErrors: [],
    recentSessions: [],
  );
}
