/// Result of scanning an image — either text (OCR) or an object (detection).
sealed class ScanResult {
  const ScanResult();
}

/// Text detected via MLKit OCR.
final class TextScanResult extends ScanResult {
  const TextScanResult({required this.detectedText, required this.language});

  final String detectedText;

  /// Detected language code, e.g. "en" or "vi".
  final String language;
}

/// Object detected via MediaPipe Object Detection.
final class ObjectScanResult extends ScanResult {
  const ObjectScanResult({
    required this.label,
    required this.confidence,
  });

  /// English label of the detected object (e.g. "sickle", "buffalo").
  final String label;

  /// Detection confidence [0.0, 1.0].
  final double confidence;
}
