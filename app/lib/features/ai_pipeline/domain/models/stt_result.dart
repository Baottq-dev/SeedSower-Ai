/// Result of a speech-to-text transcription.
class SttResult {
  const SttResult({required this.text, this.durationMs});

  /// Recognized text.
  final String text;

  /// Duration of the processed audio in milliseconds.
  final int? durationMs;

  /// Whether the transcription produced no usable text.
  bool get isEmpty => text.trim().isEmpty;
}
