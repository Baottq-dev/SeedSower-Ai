/// Detects whether a text string is predominantly Vietnamese or English.
///
/// Uses a heuristic based on Vietnamese diacritic characters which are
/// unique to the Vietnamese writing system and do not appear in English.
abstract final class LanguageDetector {
  /// Regex matching Vietnamese-specific diacritic characters.
  static final _viRegex = RegExp(
    r'[àáảãạăắặẳẵâấầẩẫậèéẻẽẹêếềểễệìíỉĩịòóỏõọôốồổỗộơớờởỡợùúủũụưứừửữựỳýỷỹỵđ'
    r'ÀÁẢÃẠĂẮẶẲẴÂẤẦẨẪẬÈÉẺẼẸÊẾỀỂỄỆÌÍỈĨỊÒÓỎÕỌÔỐỒỔỖỘƠỚỜỞỠỢÙÚỦŨỤƯỨỪỬỮỰỲÝỶỸỴĐ]',
  );

  /// Returns true if the text is predominantly Vietnamese.
  ///
  /// A text is considered Vietnamese when more than 5% of its
  /// non-whitespace characters are Vietnamese diacritic characters.
  /// This threshold is reliable because:
  /// - Vietnamese sentences almost always contain diacritics.
  /// - English never contains these characters.
  /// - Mixed sentences (Vietnamese with English words) still exceed 5%.
  static bool isVietnamese(String text) {
    if (text.trim().isEmpty) return false;
    final nonWhitespace = text.replaceAll(RegExp(r'\s'), '');
    if (nonWhitespace.isEmpty) return false;
    final viCount = _viRegex.allMatches(nonWhitespace).length;
    return viCount / nonWhitespace.length > 0.05;
  }

  /// Returns true if the text is predominantly English (not Vietnamese).
  static bool isEnglish(String text) => !isVietnamese(text);
}
