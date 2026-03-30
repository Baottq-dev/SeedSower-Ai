import 'dart:developer' as dev;
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:seedsower_ai/core/constants/model_manifest.dart';
import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/core/utils/device_info.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/audio_recorder_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/whisper_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/stt_result.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/stt_state.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/stt_repository.dart';
import 'package:seedsower_ai/features/onboarding/data/services/storage_service.dart';

/// Concrete [SttRepository] backed by [WhisperService] + [AudioRecorderService].
class SttRepositoryImpl implements SttRepository {
  SttRepositoryImpl({
    required WhisperService whisperService,
    required AudioRecorderService audioRecorderService,
    required StorageService storageService,
    required DeviceTier deviceTier,
  })  : _whisperService = whisperService,
        _audioRecorderService = audioRecorderService,
        _storageService = storageService,
        _deviceTier = deviceTier;

  final WhisperService _whisperService;
  final AudioRecorderService _audioRecorderService;
  final StorageService _storageService;
  final DeviceTier _deviceTier;

  /// Temp WAV file used for recording.
  String? _tempWavPath;

  @override
  SttState get state => _whisperService.state;

  @override
  Stream<SttState> get stateStream => _whisperService.stateStream;

  @override
  Future<void> loadModel() async {
    final manifest = getManifestForTier(_deviceTier);
    final stt = manifest.sttModel;

    // Resolve file paths: encoder, decoder, tokens are in stt.files;
    // silero_vad.onnx is the 4th file.
    final encoderPath = await _storageService.getModelFilePath(
      AiModelType.stt,
      stt.files[0].fileName,
    );
    final decoderPath = await _storageService.getModelFilePath(
      AiModelType.stt,
      stt.files[1].fileName,
    );
    final tokensPath = await _storageService.getModelFilePath(
      AiModelType.stt,
      stt.files[2].fileName,
    );
    final vadPath = await _storageService.getModelFilePath(
      AiModelType.stt,
      stt.files[3].fileName, // silero_vad.onnx
    );

    await _whisperService.loadModel(
      encoderPath: encoderPath,
      decoderPath: decoderPath,
      tokensPath: tokensPath,
      vadModelPath: vadPath,
    );
  }

  @override
  Future<void> unloadModel() => _whisperService.unloadModel();

  @override
  Future<bool> hasPermission() => _audioRecorderService.hasPermission();

  @override
  Future<SttResult> recordAndTranscribe() async {
    final hasPerms = await _audioRecorderService.hasPermission();
    if (!hasPerms) {
      throw const SttFailed(error: 'Microphone permission denied');
    }

    // Create temp file for WAV recording
    final tempDir = await Directory.systemTemp.createTemp('stt_');
    _tempWavPath = '${tempDir.path}/recording.wav';

    await _audioRecorderService.startRecording(_tempWavPath!);

    // Caller should call stopRecording() when done.
    // For now, return empty — the actual pipeline will call stop then transcribe.
    return const SttResult(text: '', durationMs: 0);
  }

  @override
  Future<void> stopRecording() async {
    await _audioRecorderService.stopRecording();
  }

  @override
  Future<SttResult> transcribeLastRecording() async {
    final wavPath = _tempWavPath;
    if (wavPath == null || !File(wavPath).existsSync()) {
      return const SttResult(text: '', durationMs: 0);
    }

    // Read WAV on isolate to avoid blocking UI.
    // sherpa_onnx readWave uses FFI, so transcription must stay on main isolate
    // but we can at least do the file I/O check here.
    final result = _whisperService.transcribeSamples(
      await Isolate.run(() => _readWavSamples(wavPath)),
    );

    // Validate: reject transcriptions containing non-Latin scripts.
    // Whisper auto-detect sometimes misidentifies English/Vietnamese speech
    // as Korean, Chinese, Japanese, Arabic, etc. Since this app only supports
    // English + Vietnamese (both use Latin script), any non-Latin characters
    // indicate a language misdetection.
    final cleaned = _filterNonLatinScript(result.text);
    if (cleaned != result.text) {
      dev.log(
        '[STT] Filtered non-Latin script: "${result.text}" → "$cleaned"',
        name: 'seedsower.stt',
      );
    }
    if (cleaned.isEmpty) {
      return const SttResult(text: '', durationMs: 0);
    }
    return SttResult(text: cleaned, durationMs: result.durationMs);
  }

  /// Removes characters from non-Latin scripts (Hangul, CJK, Japanese,
  /// Arabic, Thai, Cyrillic, Devanagari, etc.).
  ///
  /// English and Vietnamese both use Latin characters (+ diacritics),
  /// so this preserves valid transcriptions while catching Whisper
  /// language misdetections.
  static String _filterNonLatinScript(String text) {
    if (text.isEmpty) return text;
    // Keep: Basic Latin, Latin Extended (covers Vietnamese diacritics),
    // Latin Additional, common punctuation, digits, whitespace.
    // Remove: Hangul (0xAC00-0xD7AF, 0x1100-0x11FF, 0x3130-0x318F),
    //         CJK (0x4E00-0x9FFF, 0x3400-0x4DBF),
    //         Hiragana/Katakana (0x3040-0x30FF, 0x31F0-0x31FF),
    //         Arabic (0x0600-0x06FF), Thai (0x0E00-0x0E7F),
    //         Cyrillic (0x0400-0x04FF), Devanagari (0x0900-0x097F),
    //         and other non-Latin blocks.
    final buffer = StringBuffer();
    for (final rune in text.runes) {
      if (_isLatinOrCommon(rune)) {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString().trim();
  }

  /// Returns true if [rune] is a Latin-script character, digit,
  /// punctuation, or whitespace — i.e. valid in English/Vietnamese text.
  static bool _isLatinOrCommon(int rune) {
    // Basic Latin (ASCII)
    if (rune <= 0x007F) return true;
    // Latin-1 Supplement (À-ÿ, common symbols)
    if (rune >= 0x0080 && rune <= 0x00FF) return true;
    // Latin Extended-A (Ā-ſ, includes some Vietnamese)
    if (rune >= 0x0100 && rune <= 0x017F) return true;
    // Latin Extended-B (ƀ-ɏ)
    if (rune >= 0x0180 && rune <= 0x024F) return true;
    // Latin Extended Additional (Ḁ-ỿ, Vietnamese diacritics live here)
    if (rune >= 0x1E00 && rune <= 0x1EFF) return true;
    // Combining Diacritical Marks (used with Vietnamese vowels)
    if (rune >= 0x0300 && rune <= 0x036F) return true;
    // General Punctuation (en dash, em dash, quotes, ellipsis)
    if (rune >= 0x2000 && rune <= 0x206F) return true;
    // IPA Extensions (sometimes appears in pronunciation output)
    if (rune >= 0x0250 && rune <= 0x02AF) return true;
    // Spacing Modifier Letters (ˆ ˜ etc.)
    if (rune >= 0x02B0 && rune <= 0x02FF) return true;
    // Everything else is non-Latin — reject.
    return false;
  }

  @override
  Future<void> dispose() async {
    await _audioRecorderService.dispose();
    await _whisperService.dispose();
    // Clean up temp file
    if (_tempWavPath != null) {
      final file = File(_tempWavPath!);
      if (file.existsSync()) {
        await file.delete();
      }
    }
  }
}

/// Reads a WAV file and returns raw PCM Float32 samples.
///
/// This is a simplified reader for 16-bit PCM WAV files.
/// Runs on an isolate to avoid blocking the UI thread.
Float32List _readWavSamples(String wavPath) {
  final file = File(wavPath);
  final bytes = file.readAsBytesSync();
  final data = bytes.buffer.asByteData();

  // Simple WAV parser: find 'data' chunk
  // WAV header: RIFF...WAVEfmt ...data[size][samples]
  if (bytes.length < 44) return Float32List(0);

  // Find "data" subchunk
  var dataOffset = 12; // skip RIFF header
  while (dataOffset + 8 < bytes.length) {
    final chunkId = String.fromCharCodes(bytes.sublist(dataOffset, dataOffset + 4));
    final chunkSize = data.getUint32(dataOffset + 4, Endian.little);
    if (chunkId == 'data') {
      dataOffset += 8;
      final numSamples = chunkSize ~/ 2; // 16-bit = 2 bytes per sample
      final samples = Float32List(numSamples);
      for (var i = 0; i < numSamples && (dataOffset + i * 2 + 1) < bytes.length; i++) {
        final int16 = data.getInt16(dataOffset + i * 2, Endian.little);
        samples[i] = int16 / 32768.0; // normalize to [-1, 1]
      }
      return samples;
    }
    if (chunkSize == 0) {
      dataOffset += 8; // guard against infinite loop on malformed WAV
      continue;
    }
    dataOffset += 8 + chunkSize;
    if (chunkSize.isOdd) dataOffset++; // pad byte
  }

  return Float32List(0);
}
