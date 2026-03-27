import 'package:seedsower_ai/core/safety/prompt_guard.dart';
import 'package:seedsower_ai/features/memory/domain/models/student_memory.dart';

/// Builds a `[STUDENT MEMORY]` block and appends it to a base system prompt.
///
/// Design invariants:
/// 1. **Pure function.** No I/O, no randomness — same input, same output.
/// 2. **Backward compatible.** When the memory is empty, the base prompt is
///    returned unchanged, so first-launch users see zero behavior change.
/// 3. **Token budget.** The block is clamped to ~300 tokens (≈1200 chars)
///    via a coarse char-based estimator. When over budget, `Recent` is
///    dropped first, then `Errors`, then `Interests`.
/// 4. **Injection safety.** Every user-sourced string (interests, example
///    pairs, topic keywords) is passed through [PromptGuard] to strip chat
///    template tokens before rendering into the prompt. User-sourced content
///    that turns into a prompt injection attempt is dropped rather than
///    sanitized in place.
/// 5. **PII minimization.** The student's display name is only rendered
///    when [StudentProfile.displayName] is non-null — i.e. when the student
///    has explicitly opted in through the privacy dialog.
class MemoryInjector {
  MemoryInjector({PromptGuard? promptGuard})
      : _guard = promptGuard ?? PromptGuard();

  final PromptGuard _guard;

  /// Approx. token budget for the `[STUDENT MEMORY]` block.
  /// Heuristic: 1 token ≈ 4 chars for mixed VN/EN text.
  static const int _blockCharBudget = 1200;

  /// Builds the full system prompt by appending the memory block to [base].
  ///
  /// Returns [base] unchanged when [memory] is empty (backward compat).
  String buildSystemPrompt(String base, StudentMemory memory) {
    if (memory.isEmpty) return base;

    final block = _renderBlock(memory);
    if (block.isEmpty) return base;

    return '$base\n\n$block';
  }

  /// Renders the memory block as a string, starting with all sections and
  /// trimming from the end if over budget. Visible for testing.
  String _renderBlock(StudentMemory memory) {
    var profileLine = _profileLine(memory.profile);
    var errorsLine = _errorsLine(memory.topErrors);
    var recentLines = _recentLines(memory.recentSessions);

    var block = _assemble(profileLine, errorsLine, recentLines);
    if (block.length <= _blockCharBudget) return block;

    // Over budget — drop Recent first.
    recentLines = const [];
    block = _assemble(profileLine, errorsLine, recentLines);
    if (block.length <= _blockCharBudget) return block;

    // Still over — drop Errors.
    errorsLine = null;
    block = _assemble(profileLine, errorsLine, recentLines);
    if (block.length <= _blockCharBudget) return block;

    // Still over — trim interests down to 2 then 0.
    profileLine = _profileLine(
      StudentProfile(
        displayName: memory.profile.displayName,
        cefrLevel: memory.profile.cefrLevel,
        interests: memory.profile.interests.take(2).toList(),
      ),
    );
    block = _assemble(profileLine, errorsLine, recentLines);
    if (block.length <= _blockCharBudget) return block;

    profileLine = _profileLine(
      StudentProfile(
        displayName: memory.profile.displayName,
        cefrLevel: memory.profile.cefrLevel,
      ),
    );
    return _assemble(profileLine, errorsLine, recentLines);
  }

  String _assemble(
    String? profileLine,
    String? errorsLine,
    List<String> recentLines,
  ) {
    final lines = <String>['[STUDENT MEMORY]'];
    if (profileLine != null && profileLine.isNotEmpty) {
      lines.add(profileLine);
    }
    if (errorsLine != null && errorsLine.isNotEmpty) {
      lines.add(errorsLine);
    }
    if (recentLines.isNotEmpty) {
      lines.add('Recent:');
      lines.addAll(recentLines);
    }
    if (lines.length == 1) return ''; // nothing to render
    lines.add('[/STUDENT MEMORY]');
    return lines.join('\n');
  }

  // ---------------------------------------------------------------------
  // Section renderers
  // ---------------------------------------------------------------------

  String? _profileLine(StudentProfile profile) {
    final parts = <String>[];

    final safeName = profile.displayName == null
        ? null
        : _cleanOrNull(profile.displayName!);
    if (safeName != null) parts.add(safeName);

    parts.add(profile.cefrLevel.code);

    final safeInterests = profile.interests
        .map(_cleanOrNull)
        .whereType<String>()
        .toList();
    if (safeInterests.isNotEmpty) {
      parts.add('thích ${safeInterests.join(", ")}');
    }

    if (parts.isEmpty) return null;
    return 'Profile: ${parts.join(", ")}';
  }

  String? _errorsLine(List<ErrorPattern> errors) {
    if (errors.isEmpty) return null;
    final rendered = <String>[];
    for (final e in errors.take(3)) {
      rendered.add('${e.category.shortLabelVi}×${e.count}');
    }
    return 'Errors (hay mắc): ${rendered.join(", ")}';
  }

  List<String> _recentLines(List<SessionSummary> sessions) {
    if (sessions.isEmpty) return const [];
    final out = <String>[];
    for (final s in sessions.take(3)) {
      final keywords = s.topicKeywords
          .map(_cleanOrNull)
          .whereType<String>()
          .toList();
      final label = _sessionLabel(s, keywords);
      if (label == null) continue;
      out.add('- $label');
    }
    return out;
  }

  String? _sessionLabel(SessionSummary session, List<String> cleanKeywords) {
    switch (session.mode) {
      case SessionMode.mission:
        final missionId = session.missionId;
        if (missionId == null) return null;
        final safeMission = _cleanOrNull(missionId);
        if (safeMission == null) return null;
        if (cleanKeywords.isEmpty) return 'mission $safeMission';
        return 'mission $safeMission (${cleanKeywords.take(3).join(", ")})';
      case SessionMode.freeChat:
        if (cleanKeywords.isEmpty) return null;
        return 'chat: ${cleanKeywords.take(3).join(", ")}';
      case SessionMode.scan:
        if (cleanKeywords.isEmpty) return 'scan';
        return 'scan: ${cleanKeywords.take(3).join(", ")}';
    }
  }

  /// Sanitizes user-sourced text for safe inclusion in the system prompt.
  ///
  /// Returns null when [input] is empty after stripping, or when it matches
  /// a known prompt-injection pattern — dropping the value is safer than
  /// trying to rewrite it.
  String? _cleanOrNull(String input) {
    final stripped = _guard.stripInjectionTokens(input);
    if (stripped.isEmpty) return null;
    if (_guard.isPromptInjection(stripped)) return null;
    // Also reject anything containing newlines or brackets — these can break
    // out of the memory block structure.
    if (stripped.contains('\n') ||
        stripped.contains('[') ||
        stripped.contains(']')) {
      return null;
    }
    return stripped;
  }
}
