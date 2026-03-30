import 'package:seedsower_ai/core/utils/language_detector.dart';

/// A fragment of text with its language classification.
class TextSegment {
  const TextSegment({required this.text, required this.isEnglish});

  final String text;

  /// True → Kokoro (English TTS). False → Piper (Vietnamese TTS).
  final bool isEnglish;
}

/// Splits bilingual AI responses into per-language segments for TTS routing.
///
/// The SLM wraps English words/phrases in [EN]...[/EN] markers so we can
/// route them to Kokoro while Vietnamese context goes to Piper. This is more
/// reliable than a pure heuristic because the SLM knows which words it intends
/// as English teaching material.
///
/// Falls back to whole-text [LanguageDetector] when no tags are present
/// (e.g., purely English or purely Vietnamese responses).
///
/// Example input:
///   "Từ [EN]hello[/EN] nghĩa là xin chào.  Câu ví dụ: [EN]Hello, how are you?[/EN]"
/// Output segments:
///   [VI "Từ ", EN "hello", VI " nghĩa là xin chào.  Câu ví dụ: ", EN "Hello, how are you?"]
abstract final class TextSegmenter {
  /// Matches [EN]...[/EN] blocks including any embedded newlines.
  static final _tagRegex = RegExp(r'\[EN\](.*?)\[/EN\]', dotAll: true);

  /// Matches markdown bold (**text** or __text__) and italic (*text* or _text_).
  /// Strips the formatting markers while keeping the inner text.
  static final _markdownBoldRegex = RegExp(r'\*\*(.+?)\*\*');
  static final _markdownItalicRegex = RegExp(r'(?<!\*)\*(?!\*)(.+?)(?<!\*)\*(?!\*)');

  /// Removes [EN]...[/EN] tags while keeping the inner text.
  ///
  /// Safe for both complete and partial (streaming) text: only complete
  /// paired tags are stripped; any unclosed [EN] left by a partial stream
  /// will be removed by [stripTagsPartial] used during streaming.
  static String stripTags(String text) =>
      text.replaceAllMapped(_tagRegex, (m) => m.group(1)!);

  /// Removes the literal tag markers ([EN] and [/EN]) from partial text.
  ///
  /// Unlike [stripTags], this doesn't require paired tags — safe to use on
  /// streaming output where tags may be incomplete.
  static String stripTagsPartial(String text) =>
      text.replaceAll(RegExp(r'\[/?EN\]'), '');

  /// Strips markdown formatting markers (**bold**, *italic*) from text,
  /// keeping the inner content. SLMs sometimes produce markdown even when
  /// instructed not to — this prevents TTS from reading asterisks aloud
  /// and keeps the display text clean.
  static String stripMarkdown(String text) {
    // Bold first (** before *), then italic.
    var result = text.replaceAllMapped(_markdownBoldRegex, (m) => m.group(1)!);
    result = result.replaceAllMapped(_markdownItalicRegex, (m) => m.group(1)!);
    return result;
  }

  /// Splits [text] into language-homogeneous segments.
  ///
  /// Segments with [TextSegment.isEnglish] == true should be synthesised with
  /// Kokoro; false segments with Piper.
  ///
  /// If no [EN] tags are found, returns a single segment classified by
  /// [LanguageDetector.isEnglish].
  static List<TextSegment> segment(String text) {
    if (text.trim().isEmpty) return [];

    final matches = _tagRegex.allMatches(text).toList();
    if (matches.isEmpty) {
      // No tags — whole-text language detection (original behaviour).
      return [TextSegment(text: text, isEnglish: LanguageDetector.isEnglish(text))];
    }

    final segments = <TextSegment>[];
    int lastEnd = 0;

    for (final match in matches) {
      // Vietnamese context before this English tag
      if (match.start > lastEnd) {
        final before = text.substring(lastEnd, match.start);
        if (before.trim().isNotEmpty) {
          segments.add(TextSegment(text: before, isEnglish: false));
        }
      }
      // English content inside [EN]...[/EN]
      final enText = match.group(1)!;
      if (enText.trim().isNotEmpty) {
        segments.add(TextSegment(text: enText, isEnglish: true));
      }
      lastEnd = match.end;
    }

    // Remaining Vietnamese text after the last tag
    if (lastEnd < text.length) {
      final remaining = text.substring(lastEnd);
      if (remaining.trim().isNotEmpty) {
        segments.add(TextSegment(text: remaining, isEnglish: false));
      }
    }

    return segments;
  }

  /// Splits [text] into a first part and a remainder at the first `[/EN]` tag.
  ///
  /// Returns `(part1, part2)`:
  /// - [part1] ends at (and includes) the first `[/EN]` closing tag.
  /// - [part2] is everything after that tag.
  ///
  /// Returns `(text, null)` when splitting is not useful — i.e. no `[/EN]`
  /// tag exists, the captured English content is fewer than 10 characters
  /// (word too short to bother), or [part2] is whitespace-only.
  ///
  /// Used by the TTS pipeline for early-playback streaming: the first English
  /// word/phrase is synthesised with Kokoro and emitted immediately, while the
  /// rest of the response continues synthesis in the background.
  static (String part1, String? part2) splitAtFirstEnBlock(String text) {
    final closeTag = text.indexOf('[/EN]');
    if (closeTag < 0) return (text, null);

    final splitAt = closeTag + '[/EN]'.length;
    final part1 = text.substring(0, splitAt);
    final part2raw = text.substring(splitAt);

    // Find the EN content length (strip tags for minimum-length check).
    final enContent = _tagRegex.firstMatch(part1)?.group(1) ?? '';
    if (enContent.trim().length < 10) return (text, null);

    // Only split if there is meaningful remainder.
    if (part2raw.trim().isEmpty) return (text, null);

    return (part1, part2raw);
  }
}
