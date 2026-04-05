import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/prompt_templates.dart';
import 'package:seedsower_ai/features/ai_pipeline/presentation/providers/pipeline_providers.dart';
import 'package:seedsower_ai/features/scan/data/services/camera_service.dart';
import 'package:seedsower_ai/features/scan/data/services/ocr_service.dart';
import 'package:seedsower_ai/features/scan/domain/scan_state.dart';

/// Manages the Scan to Learn flow: camera init → capture → OCR → SLM vocab.
class ScanNotifier extends Notifier<ScanPhase> {
  final _camera = CameraService();
  final _ocr = OcrService();

  @override
  ScanPhase build() {
    ref.onDispose(() {
      _camera.dispose();
      _ocr.dispose();
    });
    _init();
    return const ScanInitializing();
  }

  CameraService get camera => _camera;

  Future<void> _init() async {
    try {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        state = const ScanError(message: 'Camera permission denied');
        return;
      }
      await _camera.initialize();
      state = const ScanReady();
    } catch (e) {
      state = ScanError(message: e.toString());
    }
  }

  /// Capture image, run OCR, then extract vocabulary with the SLM.
  Future<void> capture() async {
    if (state is! ScanReady) return;

    try {
      state = const ScanProcessing();

      final imageFile = await _camera.capture();
      final rawText = await _ocr.extractText(imageFile);

      if (rawText.isEmpty) {
        state = const ScanNoText();
        await Future<void>.delayed(const Duration(seconds: 2));
        state = const ScanReady();
        return;
      }

      state = ScanExtractingVocab(rawText: rawText);

      // Use SlmRepository (HybridSlmRepository) which routes to cloud
      // when online and falls back to local Llama when offline.
      // This avoids the "Model not loaded" error when the local GGUF
      // file hasn't been downloaded yet.
      final slm = ref.read(slmRepositoryProvider);
      final systemPrompt = PromptTemplates.scanVocabulary(scannedText: rawText);
      final buffer = StringBuffer();
      await for (final chunk in slm.generateResponse(
        'Extract vocabulary from the scanned text above.',
        systemPrompt: systemPrompt,
      )) {
        buffer.write(chunk);
      }

      final vocabItems = _parseVocabResponse(buffer.toString());
      state = ScanComplete(rawText: rawText, vocabItems: vocabItems);
    } catch (e) {
      state = ScanError(message: e.toString());
    }
  }

  /// Reset to camera-ready state.
  void reset() {
    state = const ScanReady();
  }

  /// Parse the SLM response lines into [ScannedVocabItem] list.
  static List<ScannedVocabItem> _parseVocabResponse(String response) {
    final items = <ScannedVocabItem>[];
    for (final line in response.split('\n')) {
      final parts = line.split('|');
      if (parts.length < 4) continue;

      String extract(String part, String key) {
        final idx = part.indexOf('$key:');
        if (idx < 0) return '';
        return part.substring(idx + key.length + 1).trim();
      }

      final word = extract(parts[0], 'WORD');
      final meaning = extract(parts[1], 'MEANING');
      final meaningVi = extract(parts[2], 'NGHĨA');
      final example = extract(parts[3], 'EXAMPLE');

      if (word.isNotEmpty && meaning.isNotEmpty) {
        items.add(ScannedVocabItem(
          word: word,
          meaning: meaning,
          meaningVi: meaningVi,
          example: example,
        ));
      }
    }
    return items;
  }
}

final scanProvider = NotifierProvider<ScanNotifier, ScanPhase>(
  ScanNotifier.new,
);
