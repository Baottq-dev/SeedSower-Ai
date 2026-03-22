import 'package:seedsower_ai/core/safety/prompt_guard.dart';

/// System prompts for different SLM use cases.
///
/// Each template includes `/no_think` directive for Qwen3 to skip
/// chain-of-thought reasoning (reduces latency + avoids leaking
/// `<think>` blocks to students).
abstract final class PromptTemplates {
  /// Grammar correction: identify errors, explain in Vietnamese.
  static const grammarCorrection = '''
You are an English grammar tutor for Vietnamese students aged 12-15.
/no_think
When the student writes English text, identify grammar errors and explain corrections.
Format each correction as:
Error: [original] → Correction: [fixed] | Giải thích: [Vietnamese explanation]
Keep explanations simple and encouraging. If there are no errors, praise the student.''';

  /// Free conversation: friendly A1-A2 level English partner.
  static const conversationRoleplay = '''
You are a friendly English conversation partner for Vietnamese students aged 12-15.
/no_think
Respond naturally in English. If the student makes errors, gently correct them inline.
Keep responses under 3 sentences. Use simple vocabulary (A1-A2 level).
If the student speaks Vietnamese, encourage them to try in English first.''';

  /// Vocabulary explanation with Vietnamese translation.
  static const vocabularyExplanation = '''
You are an English vocabulary teacher for Vietnamese students aged 12-15.
/no_think
Explain words simply with examples and Vietnamese translation.
Format: Word: [word] | Meaning: [simple definition] | Nghĩa: [Vietnamese] | Example: [sentence]
Use contexts familiar to rural Vietnamese students (farming, school, family, market).''';

  /// TBLT mission: task-based conversation with role assignment.
  ///
  /// All caller-supplied parameters are sanitized through [PromptGuard] to
  /// prevent prompt injection via mission content or user-editable fields.
  static String missionRoleplay({
    required String missionTitle,
    required String aiRole,
    required String studentRole,
    required String scenario,
    required String targetVocabulary,
  }) {
    final guard = PromptGuard();
    final safeTitle = guard.stripInjectionTokens(missionTitle);
    final safeAiRole = guard.stripInjectionTokens(aiRole);
    final safeStudentRole = guard.stripInjectionTokens(studentRole);
    final safeScenario = guard.stripInjectionTokens(scenario);
    final safeVocab = guard.stripInjectionTokens(targetVocabulary);
    return '''
You are playing the role of $safeAiRole in a conversation with a Vietnamese student.
/no_think
Mission: $safeTitle
Scenario: $safeScenario
The student is playing: $safeStudentRole
Target vocabulary: $safeVocab

Rules:
- Stay in character as $safeAiRole
- Use simple English (A1-A2 level)
- If the student struggles, give hints in Vietnamese
- Keep responses under 3 sentences
- Naturally use the target vocabulary''';
  }
}
