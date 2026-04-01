/// Categories of English grammar errors tracked for the long-term memory
/// block. Kept coarse on purpose — the memory block only needs a few high-
/// signal categories, not full linguistic taxonomy.
enum ErrorCategory {
  pastTense,
  article,
  plural,
  pronoun,
  wordOrder,
  spelling,
  pronunciation,
  verbForm,
  thirdPersonS,
  preposition,
  lexicalChoice,
  other;

  /// Serializes to the string stored in the `error_pattern_table.category`
  /// column. Deliberately matches [name] so DB rows stay human-readable.
  String get storageKey => name;

  /// Parses a storage key back into an [ErrorCategory], returning
  /// [ErrorCategory.other] for unknown values (forward-compat).
  static ErrorCategory fromStorageKey(String key) {
    // Handle legacy alias: JSON uses "plurality", enum uses "plural".
    if (key == 'plurality') return ErrorCategory.plural;
    for (final value in ErrorCategory.values) {
      if (value.name == key) return value;
    }
    return ErrorCategory.other;
  }

  /// Short Vietnamese label used inside the memory block. Kept deliberately
  /// terse to minimize token spend.
  String get shortLabelVi {
    switch (this) {
      case ErrorCategory.pastTense:
        return 'quá khứ';
      case ErrorCategory.article:
        return 'mạo từ';
      case ErrorCategory.plural:
        return 'số nhiều';
      case ErrorCategory.pronoun:
        return 'đại từ';
      case ErrorCategory.wordOrder:
        return 'trật tự từ';
      case ErrorCategory.spelling:
        return 'chính tả';
      case ErrorCategory.pronunciation:
        return 'phát âm';
      case ErrorCategory.verbForm:
        return 'chia động từ';
      case ErrorCategory.thirdPersonS:
        return 'ngôi 3 số ít';
      case ErrorCategory.preposition:
        return 'giới từ';
      case ErrorCategory.lexicalChoice:
        return 'chọn từ';
      case ErrorCategory.other:
        return 'khác';
    }
  }
}
