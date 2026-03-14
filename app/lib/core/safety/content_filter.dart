/// Result of filtering text through [ContentFilter.filterOutput].
class FilterResult {
  const FilterResult({
    required this.text,
    required this.wasFiltered,
    this.reason,
  });

  /// The (possibly modified) text after filtering.
  final String text;

  /// Whether the text was modified or flagged.
  final bool wasFiltered;

  /// Human-readable reason if [wasFiltered] is true.
  final String? reason;
}

/// Sanitizes and filters text for child safety.
///
/// Used to:
/// - Sanitize student input before passing to the SLM.
/// - Filter SLM output before display or TTS playback.
class ContentFilter {
  ContentFilter();

  // AI model special tokens to strip.
  static final _aiTokenPattern = RegExp(
    r'<\|im_start\|>|<\|im_end\|>|<\|system\|>|<\|user\|>|<\|assistant\|>'
    r'|\[INST\]|\[/INST\]|<<SYS>>|<</SYS>>',
  );

  // <think>...</think> blocks produced by Qwen3 thinking mode.
  static final _thinkBlockPattern = RegExp(
    r'<think>[\s\S]*?</think>',
    caseSensitive: false,
  );

  // Blocklist patterns — simple regexes for MVP.
  // Categories: profanity, violence, self-harm, drugs, weapons, sexual content.
  static final List<RegExp> _blocklist = [
    // Common profanity (English)
    RegExp(r'\bf+u+c+k\w*\b', caseSensitive: false),
    RegExp(r'\bs+h+i+t+\b', caseSensitive: false),
    RegExp(r'\bb+i+t+c+h+\b', caseSensitive: false),
    RegExp(r'\ba+s+s+h+o+l+e+\b', caseSensitive: false),
    // Violence
    RegExp(r'\b(kill yourself|go die|commit suicide)\b', caseSensitive: false),
    // Weapons
    RegExp(r'\b(how to make a bomb|build a weapon)\b', caseSensitive: false),
    // Drugs
    RegExp(r'\b(how to get high|buy drugs|cocaine|heroin|meth)\b',
        caseSensitive: false),
  ];

  /// Sanitize student input before passing to the SLM.
  ///
  /// - Trims and limits to 500 characters.
  /// - Strips AI special tokens.
  /// - Strips URLs.
  /// - Strips basic HTML.
  String sanitizeInput(String text) {
    var result = text.trim();

    // Limit length
    if (result.length > 500) {
      result = result.substring(0, 500);
    }

    // Strip AI tokens
    result = result.replaceAll(_aiTokenPattern, '');

    // Strip URLs
    result = result.replaceAll(
      RegExp(r'https?://\S+', caseSensitive: false),
      '',
    );

    // Strip basic HTML tags
    result = result.replaceAll(RegExp(r'<[^>]+>'), '');

    return result.trim();
  }

  /// Filter SLM output before display or TTS playback.
  ///
  /// - Strips `<think>...</think>` blocks.
  /// - Checks against blocklist.
  FilterResult filterOutput(String text) {
    // Strip thinking blocks first
    final result = text.replaceAll(_thinkBlockPattern, '').trim();

    // Check blocklist
    for (final pattern in _blocklist) {
      if (pattern.hasMatch(result)) {
        return const FilterResult(
          text: '',
          wasFiltered: true,
          reason: 'blocked_content',
        );
      }
    }

    final wasFiltered = result != text.trim();
    return FilterResult(text: result, wasFiltered: wasFiltered);
  }

  /// Returns true if [text] contains any blocked content.
  bool containsBlockedContent(String text) {
    for (final pattern in _blocklist) {
      if (pattern.hasMatch(text)) return true;
    }
    return false;
  }
}
