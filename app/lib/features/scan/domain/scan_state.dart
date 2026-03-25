/// A parsed vocabulary item extracted from scanned text by the SLM.
class ScannedVocabItem {
  const ScannedVocabItem({
    required this.word,
    required this.meaning,
    required this.meaningVi,
    required this.example,
  });

  final String word;
  final String meaning;
  final String meaningVi;
  final String example;
}

/// State machine for the Scan to Learn flow.
sealed class ScanPhase {
  const ScanPhase();
}

/// Camera is initializing.
final class ScanInitializing extends ScanPhase {
  const ScanInitializing();
}

/// Camera ready — waiting for student to capture.
final class ScanReady extends ScanPhase {
  const ScanReady();
}

/// OCR running on captured image.
final class ScanProcessing extends ScanPhase {
  const ScanProcessing();
}

/// OCR found no text.
final class ScanNoText extends ScanPhase {
  const ScanNoText();
}

/// SLM is extracting vocabulary from OCR text.
final class ScanExtractingVocab extends ScanPhase {
  const ScanExtractingVocab({required this.rawText});
  final String rawText;
}

/// Vocabulary extracted — student can learn or practice.
final class ScanComplete extends ScanPhase {
  const ScanComplete({
    required this.rawText,
    required this.vocabItems,
  });
  final String rawText;
  final List<ScannedVocabItem> vocabItems;
}

/// An error occurred during scan.
final class ScanError extends ScanPhase {
  const ScanError({required this.message});
  final String message;
}
