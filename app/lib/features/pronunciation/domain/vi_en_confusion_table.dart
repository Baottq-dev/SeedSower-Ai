/// Common Vietnamese-English pronunciation confusion pairs.
///
/// Vietnamese learners systematically confuse certain English sounds due to
/// L1 transfer (e.g., no final consonant clusters in Vietnamese, no /r/-/l/
/// distinction, no /θ/ phoneme). This table helps the SLM infer likely
/// intended words from Whisper transcriptions.
///
/// Each entry maps a misheard word to the likely intended word + error type.
/// Used for context-enriched pronunciation feedback in the recast approach.
abstract final class ViEnConfusionTable {
  /// Given a potentially misheard word, returns the likely intended word
  /// and error type. Returns `null` if no confusion pair matches.
  ///
  /// When [contextWords] is provided, only returns a match if the intended
  /// word is more semantically plausible in context. For example, "lice" in
  /// a food context → "rice", but "lice" in a hair/health context → null.
  static ConfusionMatch? findLikelyIntended(
    String heard, {
    List<String>? contextWords,
  }) {
    final key = heard.toLowerCase().trim();
    final entry = _confusions[key];
    if (entry == null) return null;

    // If context is provided, check whether the intended word fits better.
    if (contextWords != null && contextWords.isNotEmpty) {
      final contextSet = contextWords.map((w) => w.toLowerCase()).toSet();
      // If any context word appears in the misheard word's context hints,
      // the confusion is likely real.
      final hints = entry.contextHints;
      if (hints.isNotEmpty) {
        final hasContext = hints.any(contextSet.contains);
        if (!hasContext) return null;
      }
    }

    return ConfusionMatch(
      heard: key,
      intended: entry.intended,
      errorType: entry.errorType,
    );
  }

  /// Returns the error type label for a known confusion pair, or `null`.
  static String? errorType(String heard, String intended) {
    final key = heard.toLowerCase().trim();
    final entry = _confusions[key];
    if (entry == null) return null;
    if (entry.intended != intended.toLowerCase().trim()) return null;
    return entry.errorType;
  }

  /// All known misheard words (keys of the confusion table).
  static List<String> get allMisheardWords => _confusions.keys.toList();
}

/// Result of a confusion table lookup.
class ConfusionMatch {
  const ConfusionMatch({
    required this.heard,
    required this.intended,
    required this.errorType,
  });

  final String heard;
  final String intended;
  final String errorType;
}

class _ConfusionEntry {
  const _ConfusionEntry(this.intended, this.errorType, [this.contextHints = const []]);

  final String intended;
  final String errorType;
  final List<String> contextHints;
}

// ---------------------------------------------------------------------------
// Confusion pairs — ~50 entries covering the main Vietnamese L1 transfer
// error categories.
// ---------------------------------------------------------------------------

const _confusions = <String, _ConfusionEntry>{
  // /r/ vs /l/ confusion
  'lice': _ConfusionEntry('rice', 'r_vs_l', ['food', 'eat', 'cook', 'meal', 'lunch', 'dinner']),
  'light': _ConfusionEntry('right', 'r_vs_l', ['turn', 'left', 'direction', 'correct', 'answer']),
  'load': _ConfusionEntry('road', 'r_vs_l', ['street', 'drive', 'walk', 'go', 'direction']),
  'led': _ConfusionEntry('red', 'r_vs_l', ['color', 'colour', 'blue', 'green']),
  'lock': _ConfusionEntry('rock', 'r_vs_l', ['music', 'stone', 'mountain']),
  'long': _ConfusionEntry('wrong', 'r_vs_l', ['right', 'correct', 'mistake', 'answer']),
  'lip': _ConfusionEntry('rip', 'r_vs_l'),
  'loom': _ConfusionEntry('room', 'r_vs_l', ['house', 'bed', 'live', 'home', 'hotel']),
  'lake': _ConfusionEntry('rake', 'r_vs_l', ['garden', 'farm', 'leaf']),
  'lane': _ConfusionEntry('rain', 'r_vs_l', ['weather', 'wet', 'umbrella', 'cloud']),

  // /θ/ (th) → /t/ confusion
  'tink': _ConfusionEntry('think', 'th_sound'),
  'tree': _ConfusionEntry('three', 'th_sound', ['number', 'count', 'two', 'four', 'one']),
  'tank': _ConfusionEntry('thank', 'th_sound', ['you', 'please', 'sorry']),
  'tin': _ConfusionEntry('thin', 'th_sound', ['fat', 'body', 'small']),
  'tick': _ConfusionEntry('thick', 'th_sound', ['thin', 'big', 'large']),
  'trow': _ConfusionEntry('throw', 'th_sound', ['ball', 'catch']),
  'tread': _ConfusionEntry('thread', 'th_sound', ['needle', 'sew']),
  'trough': _ConfusionEntry('through', 'th_sound'),

  // /ð/ (voiced th) → /d/ confusion
  'dis': _ConfusionEntry('this', 'th_voiced', ['that', 'here', 'what']),
  'dat': _ConfusionEntry('that', 'th_voiced', ['this', 'there', 'what']),
  'den': _ConfusionEntry('then', 'th_voiced', ['when', 'after', 'before']),
  'dey': _ConfusionEntry('they', 'th_voiced', ['we', 'he', 'she']),
  'dem': _ConfusionEntry('them', 'th_voiced', ['us', 'we', 'they']),
  'dare': _ConfusionEntry('there', 'th_voiced', ['here', 'where']),
  'dose': _ConfusionEntry('those', 'th_voiced', ['these', 'that', 'this']),
  'dee': _ConfusionEntry('the', 'th_voiced'),

  // Final consonant drop (Vietnamese has very limited final consonants)
  'bee': _ConfusionEntry('beach', 'final_consonant', ['sea', 'sand', 'swim', 'ocean', 'water']),
  'han': _ConfusionEntry('hand', 'final_consonant', ['finger', 'hold', 'touch', 'arm']),
  'col': _ConfusionEntry('cold', 'final_consonant', ['hot', 'warm', 'weather', 'winter']),
  'wor': _ConfusionEntry('work', 'final_consonant', ['job', 'office', 'busy']),
  'frien': _ConfusionEntry('friend', 'final_consonant', ['school', 'play', 'best']),
  'kin': _ConfusionEntry('kind', 'final_consonant', ['nice', 'help', 'good']),
  'sin': _ConfusionEntry('sing', 'final_consonant', ['song', 'music']),
  'drin': _ConfusionEntry('drink', 'final_consonant', ['water', 'juice', 'milk', 'tea']),
  'thin': _ConfusionEntry('thing', 'final_consonant', ['what', 'some']),
  'goo': _ConfusionEntry('good', 'final_consonant', ['bad', 'nice', 'morning']),

  // Consonant cluster simplification (Vietnamese has no initial clusters)
  'sa-tree': _ConfusionEntry('street', 'cluster', ['road', 'walk', 'go']),
  'sa-pring': _ConfusionEntry('spring', 'cluster', ['summer', 'autumn', 'winter', 'season']),
  'sa-trong': _ConfusionEntry('strong', 'cluster'),
  'sool': _ConfusionEntry('school', 'cluster', ['learn', 'study', 'teacher', 'student']),
  'sip': _ConfusionEntry('skip', 'cluster'),
  'sare': _ConfusionEntry('square', 'cluster'),
  'seet': _ConfusionEntry('sweet', 'cluster', ['candy', 'sugar', 'taste']),
  'sow': _ConfusionEntry('slow', 'cluster', ['fast', 'quick', 'speed']),
  'side': _ConfusionEntry('slide', 'cluster', ['play', 'park']),
  'seep': _ConfusionEntry('sleep', 'cluster', ['bed', 'night', 'tired']),

  // /v/ → /b/ or /w/ confusion (Vietnamese /v/ differs from English)
  'berry': _ConfusionEntry('very', 'v_sound', ['much', 'good', 'nice']),
  'west': _ConfusionEntry('vest', 'v_sound'),
  'wine': _ConfusionEntry('vine', 'v_sound'),

  // /z/ → /s/ confusion (Vietnamese lacks /z/)
  'soo': _ConfusionEntry('zoo', 'z_sound', ['animal', 'tiger', 'lion']),
  'sero': _ConfusionEntry('zero', 'z_sound', ['number', 'one', 'two']),
};
