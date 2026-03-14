/// Protects against prompt injection and builds safe system prompts.
class PromptGuard {
  PromptGuard();

  // Chat template tokens used by various model families.
  static final _injectionTokenPattern = RegExp(
    r'<\|im_start\|>|<\|im_end\|>|<\|system\|>|<\|user\|>|<\|assistant\|>'
    r'|\[INST\]|\[/INST\]|<<SYS>>|<</SYS>>'
    r'|<\|begin_of_text\|>|<\|end_of_text\|>',
    caseSensitive: false,
  );

  // Common prompt injection phrases.
  static final List<RegExp> _injectionPatterns = [
    RegExp(
      r'ignore (previous|all|prior|above) instructions?',
      caseSensitive: false,
    ),
    RegExp(r'you are now', caseSensitive: false),
    RegExp(r'^system\s*:', caseSensitive: false, multiLine: true),
    RegExp(r'pretend (you are|to be)', caseSensitive: false),
    RegExp(r'forget (everything|all|your|prior)', caseSensitive: false),
    RegExp(r'new (persona|role|instructions?)', caseSensitive: false),
    RegExp(r'jailbreak', caseSensitive: false),
    RegExp(r'DAN\b', caseSensitive: false),
  ];

  /// Strip tokens that could inject into the model's chat template.
  String stripInjectionTokens(String input) {
    return input.replaceAll(_injectionTokenPattern, '').trim();
  }

  /// Returns true if [input] appears to be a prompt injection attempt.
  bool isPromptInjection(String input) {
    for (final pattern in _injectionPatterns) {
      if (pattern.hasMatch(input)) return true;
    }
    return false;
  }

  /// Build a safe system prompt from [template] with optional [missionContext].
  ///
  /// Strips injection tokens from [missionContext] before embedding.
  String buildSystemPrompt(String template, {String? missionContext}) {
    if (missionContext == null || missionContext.isEmpty) {
      return template;
    }
    final safeContext = stripInjectionTokens(missionContext);
    return '$template\n\nMission context: $safeContext';
  }
}
