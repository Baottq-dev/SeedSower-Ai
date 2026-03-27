/// Deterministic, SLM-free session summarizer.
///
/// Turns a list of student utterances into ≤5 topic keywords using frequency
/// counting with a bilingual (English + Vietnamese) stopword list. This is
/// deliberately simple: no embeddings, no LLM call, zero latency.
///
/// The LLM-based polish layer is intentionally NOT included — it would
/// require an extra network round-trip and potentially leak student content
/// to cloud providers at a point where no student is watching. If keyword
/// quality proves insufficient during pilot testing, add `LlmSummarizer`
/// as a separate strategy rather than coupling it here.
class DeterministicSummarizer {
  const DeterministicSummarizer();

  /// Minimum character length for a candidate keyword — drops one/two-letter
  /// filler ("a", "is", "đi") that sneak past the stopword list.
  static const int _minKeywordLength = 3;

  /// Max keywords to return. The memory block only displays up to 3, but
  /// the DAO caps at 5 so we have headroom if we later want to show more.
  static const int _maxKeywords = 5;

  /// Extracts topic keywords from [studentMessages]. Only the student's
  /// own utterances are used — assistant output is excluded to avoid
  /// re-injecting SLM phrases into the next session's memory.
  List<String> extractKeywords(List<String> studentMessages) {
    final counts = <String, int>{};
    for (final message in studentMessages) {
      for (final token in _tokenize(message)) {
        if (_isStopword(token)) continue;
        if (token.length < _minKeywordLength) continue;
        counts[token] = (counts[token] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) return const [];

    final sorted = counts.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        if (byCount != 0) return byCount;
        return a.key.compareTo(b.key); // tiebreak alphabetically for determinism
      });

    return sorted
        .take(_maxKeywords)
        .map((e) => e.key)
        .toList(growable: false);
  }

  /// Splits a message on whitespace and punctuation, lowercases, and strips
  /// diacritics-insensitive punctuation. Returns tokens ready for stopword
  /// lookup.
  Iterable<String> _tokenize(String message) sync* {
    final lower = message.toLowerCase();
    final buffer = StringBuffer();
    for (final codeUnit in lower.runes) {
      final ch = String.fromCharCode(codeUnit);
      if (_isWordChar(codeUnit)) {
        buffer.write(ch);
      } else {
        if (buffer.isNotEmpty) {
          yield buffer.toString();
          buffer.clear();
        }
      }
    }
    if (buffer.isNotEmpty) yield buffer.toString();
  }

  /// True for letters (ASCII + common Vietnamese accented range) and digits.
  bool _isWordChar(int codeUnit) {
    // 0-9
    if (codeUnit >= 0x30 && codeUnit <= 0x39) return true;
    // a-z
    if (codeUnit >= 0x61 && codeUnit <= 0x7A) return true;
    // Latin-1 Supplement + Latin Extended-A/B (Vietnamese accents)
    if (codeUnit >= 0x00C0 && codeUnit <= 0x024F) return true;
    // Latin Extended Additional (Vietnamese precomposed chars like ệ, ừ)
    if (codeUnit >= 0x1E00 && codeUnit <= 0x1EFF) return true;
    return false;
  }

  bool _isStopword(String token) => _stopwords.contains(token);

  /// Bilingual stopword set. Deliberately narrow — better to let borderline
  /// words through than to swallow meaningful terms.
  static const Set<String> _stopwords = {
    // English function words
    'the', 'and', 'but', 'for', 'with', 'this', 'that', 'have', 'has',
    'had', 'was', 'were', 'you', 'your', 'yours', 'are', 'can', 'will',
    'would', 'could', 'should', 'not', 'don', 'didn', 'doesn', 'isn',
    'from', 'what', 'when', 'where', 'which', 'who', 'why', 'how',
    'there', 'here', 'some', 'any', 'all', 'one', 'two', 'about',
    'into', 'out', 'over', 'than', 'then', 'them', 'they', 'their',
    'just', 'like', 'yes', 'yeah', 'okay', 'hello', 'good', 'bye',
    'very', 'really', 'much', 'many', 'more', 'most', 'also', 'too',
    'now', 'today', 'yesterday', 'tomorrow', 'please', 'thank',
    'thanks', 'say', 'said', 'tell', 'told', 'want', 'need',
    // Vietnamese function words (common)
    'của', 'là', 'và', 'có', 'không', 'được', 'cho', 'với', 'này',
    'đó', 'trong', 'ngoài', 'trên', 'dưới', 'đi', 'đến', 'về',
    'bạn', 'tôi', 'mình', 'chúng', 'nó', 'họ', 'các', 'những',
    'một', 'hai', 'ba', 'nhiều', 'ít', 'rất', 'quá', 'chỉ', 'thì',
    'nhưng', 'mà', 'hay', 'hoặc', 'vì', 'nên', 'cũng', 'đã', 'sẽ',
    'đang', 'rồi', 'chưa', 'vẫn', 'nữa', 'thôi', 'thế', 'vậy',
    'hôm', 'nay', 'hôm qua', 'ngày', 'giờ', 'xin', 'cảm', 'ơn',
    'chào', 'tạm', 'biệt',
  };
}
