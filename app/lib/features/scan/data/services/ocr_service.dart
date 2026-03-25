import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Wraps Google ML Kit text recognition for on-device OCR.
///
/// Fully offline — no data is sent to the cloud.
class OcrService {
  OcrService() : _recognizer = TextRecognizer();

  final TextRecognizer _recognizer;

  /// Extract all text from an image file.
  ///
  /// Returns an empty string if no text is detected.
  Future<String> extractText(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final result = await _recognizer.processImage(inputImage);
    return result.text.trim();
  }

  /// Release ML Kit resources.
  void dispose() {
    _recognizer.close();
  }
}
