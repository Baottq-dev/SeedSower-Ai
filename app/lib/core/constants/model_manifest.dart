import 'package:seedsower_ai/core/utils/device_info.dart';

/// AI model type.
enum AiModelType { stt, slm, tts }

/// Metadata for a single AI model file.
class ModelInfo {
  const ModelInfo({
    required this.name,
    required this.type,
    required this.fileName,
    required this.downloadUrl,
    required this.fileSizeBytes,
    required this.sha256Hash,
    required this.requiredRamBytes,
    required this.description,
  });

  final String name;
  final AiModelType type;
  final String fileName;
  final String downloadUrl;
  final int fileSizeBytes;
  final String sha256Hash;
  final int requiredRamBytes;
  final String description;

  double get fileSizeMb => fileSizeBytes / (1024 * 1024);
  double get requiredRamGb => requiredRamBytes / (1024 * 1024 * 1024);
}

/// Model manifest for a device tier.
sealed class TierManifest {
  const TierManifest();

  DeviceTier get tier;
  ModelInfo get sttModel;
  ModelInfo get slmModel;
  ModelInfo get ttsModel;

  int get totalDownloadSizeBytes =>
      sttModel.fileSizeBytes + slmModel.fileSizeBytes + ttsModel.fileSizeBytes;

  int get peakRamBytes;

  double get peakRamGb => peakRamBytes / (1024 * 1024 * 1024);

  /// Models ordered by download size ascending (TTS → STT → SLM).
  List<ModelInfo> get allModels => [ttsModel, sttModel, slmModel];
}

/// Tier 1: 6GB device — Qwen3-4B Q4_K_M + Whisper Small + Kokoro-82M INT8
final class Tier1Manifest extends TierManifest {
  const Tier1Manifest();

  @override
  DeviceTier get tier => DeviceTier.tier1Standard;

  @override
  ModelInfo get sttModel => const ModelInfo(
        name: 'Whisper Small ONNX',
        type: AiModelType.stt,
        fileName: 'whisper-small.onnx',
        downloadUrl: '', // TODO: fill in Sprint 2
        fileSizeBytes: 300 * 1024 * 1024, // ~300MB
        sha256Hash: '', // TODO: fill in Sprint 2
        requiredRamBytes: 500 * 1024 * 1024, // ~500MB
        description: 'OpenAI Whisper Small — English STT',
      );

  @override
  ModelInfo get slmModel => const ModelInfo(
        name: 'Qwen3-4B Q4_K_M',
        type: AiModelType.slm,
        fileName: 'qwen3-4b-q4_k_m.gguf',
        downloadUrl: '', // TODO: fill in Sprint 2
        fileSizeBytes: 2500 * 1024 * 1024, // ~2.5GB
        sha256Hash: '', // TODO: fill in Sprint 2
        requiredRamBytes: 3972844748, // ~3.7GB
        description: 'Qwen3-4B Q4_K_M — Bilingual Vietnamese/English SLM',
      );

  @override
  ModelInfo get ttsModel => const ModelInfo(
        name: 'Kokoro-82M INT8',
        type: AiModelType.tts,
        fileName: 'kokoro-v0_19-int8.onnx',
        downloadUrl: '', // TODO: fill in Sprint 2
        fileSizeBytes: 80 * 1024 * 1024, // ~80MB
        sha256Hash: '', // TODO: fill in Sprint 2
        requiredRamBytes: 150 * 1024 * 1024, // ~150MB
        description: 'Kokoro-82M INT8 — 11 English voices',
      );

  @override
  int get peakRamBytes => 4133852774; // ~3.85GB
}

/// Tier 2: 8GB+ device — Qwen3-4B Q5_K_M + Whisper Small + Kokoro-82M
final class Tier2Manifest extends TierManifest {
  const Tier2Manifest();

  @override
  DeviceTier get tier => DeviceTier.tier2Optimal;

  @override
  ModelInfo get sttModel => const ModelInfo(
        name: 'Whisper Small ONNX',
        type: AiModelType.stt,
        fileName: 'whisper-small.onnx',
        downloadUrl: '',
        fileSizeBytes: 300 * 1024 * 1024,
        sha256Hash: '',
        requiredRamBytes: 500 * 1024 * 1024,
        description: 'OpenAI Whisper Small — English STT',
      );

  @override
  ModelInfo get slmModel => const ModelInfo(
        name: 'Qwen3-4B Q5_K_M',
        type: AiModelType.slm,
        fileName: 'qwen3-4b-q5_k_m.gguf',
        downloadUrl: '',
        fileSizeBytes: 2800 * 1024 * 1024, // ~2.8GB
        sha256Hash: '',
        requiredRamBytes: 4187593113, // ~3.9GB
        description: 'Qwen3-4B Q5_K_M — Higher quality bilingual SLM',
      );

  @override
  ModelInfo get ttsModel => const ModelInfo(
        name: 'Kokoro-82M',
        type: AiModelType.tts,
        fileName: 'kokoro-v0_19.onnx',
        downloadUrl: '',
        fileSizeBytes: 80 * 1024 * 1024,
        sha256Hash: '',
        requiredRamBytes: 150 * 1024 * 1024,
        description: 'Kokoro-82M — 11 English voices',
      );

  @override
  int get peakRamBytes => 4348824166; // SLM+TTS coexist
}

/// Tier 3: 4GB fallback — Qwen3-0.6B Q4 + Whisper Tiny + Kokoro-82M INT8
final class Tier3Manifest extends TierManifest {
  const Tier3Manifest();

  @override
  DeviceTier get tier => DeviceTier.tier3Basic;

  @override
  ModelInfo get sttModel => const ModelInfo(
        name: 'Whisper Tiny INT8 ONNX',
        type: AiModelType.stt,
        fileName: 'whisper-tiny-int8.onnx',
        downloadUrl: '',
        fileSizeBytes: 75 * 1024 * 1024, // ~75MB
        sha256Hash: '',
        requiredRamBytes: 150 * 1024 * 1024,
        description: 'OpenAI Whisper Tiny INT8 — Lightweight STT',
      );

  @override
  ModelInfo get slmModel => const ModelInfo(
        name: 'Qwen3-0.6B Q4',
        type: AiModelType.slm,
        fileName: 'qwen3-0.6b-q4.gguf',
        downloadUrl: '',
        fileSizeBytes: 400 * 1024 * 1024, // ~400MB
        sha256Hash: '',
        requiredRamBytes: 700 * 1024 * 1024, // ~700MB
        description: 'Qwen3-0.6B Q4 — Compact bilingual SLM',
      );

  @override
  ModelInfo get ttsModel => const ModelInfo(
        name: 'Kokoro-82M INT8',
        type: AiModelType.tts,
        fileName: 'kokoro-v0_19-int8.onnx',
        downloadUrl: '',
        fileSizeBytes: 80 * 1024 * 1024,
        sha256Hash: '',
        requiredRamBytes: 150 * 1024 * 1024,
        description: 'Kokoro-82M INT8 — 11 English voices',
      );

  @override
  int get peakRamBytes => 1073741824; // ~1.0GB
}

/// Returns the appropriate manifest for a device tier.
TierManifest getManifestForTier(DeviceTier tier) => switch (tier) {
      DeviceTier.tier1Standard => const Tier1Manifest(),
      DeviceTier.tier2Optimal => const Tier2Manifest(),
      DeviceTier.tier3Basic => const Tier3Manifest(),
      DeviceTier.unsupported => const Tier3Manifest(), // fallback to smallest
    };
