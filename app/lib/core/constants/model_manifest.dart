import 'package:seedsower_ai/core/utils/device_info.dart';

/// AI model type.
enum AiModelType { stt, slm, tts, ttsVi }

/// A single downloadable file within a model.
class ModelFileEntry {
  const ModelFileEntry({
    required this.fileName,
    required this.downloadUrl,
    required this.fileSizeBytes,
    required this.sha256Hash,
  });

  final String fileName;
  final String downloadUrl;
  final int fileSizeBytes;
  final String sha256Hash;

  double get fileSizeMb => fileSizeBytes / (1024 * 1024);
}

/// Info for models distributed as a compressed archive (e.g. Kokoro tar.bz2).
class ArchiveInfo {
  const ArchiveInfo({
    required this.downloadUrl,
    required this.fileSizeBytes,
    required this.sha256Hash,
    required this.extractedDirName,
  });

  /// URL of the archive file.
  final String downloadUrl;

  /// Size of the compressed archive in bytes.
  final int fileSizeBytes;

  /// SHA-256 hash of the archive file.
  final String sha256Hash;

  /// Directory name after extraction (e.g. "kokoro-int8-en-v0_19").
  final String extractedDirName;
}

/// Metadata for an AI model (may consist of multiple files).
class ModelInfo {
  const ModelInfo({
    required this.name,
    required this.type,
    required this.files,
    required this.requiredRamBytes,
    required this.description,
    this.archive,
  });

  final String name;
  final AiModelType type;

  /// Individual files that make up this model on disk.
  final List<ModelFileEntry> files;

  final int requiredRamBytes;
  final String description;

  /// If non-null, the model is downloaded as an archive and extracted.
  /// [files] then describes the expected contents for verification.
  final ArchiveInfo? archive;

  /// Whether this model is downloaded as a compressed archive.
  bool get isArchive => archive != null;

  /// Total bytes to download (archive size if archived, sum of files otherwise).
  int get downloadSizeBytes =>
      archive?.fileSizeBytes ??
      files.fold(0, (sum, f) => sum + f.fileSizeBytes);

  /// Total bytes on disk after download + extraction.
  int get diskSizeBytes => files.fold(0, (sum, f) => sum + f.fileSizeBytes);

  double get downloadSizeMb => downloadSizeBytes / (1024 * 1024);
  double get requiredRamGb => requiredRamBytes / (1024 * 1024 * 1024);
}

/// Model manifest for a device tier.
sealed class TierManifest {
  const TierManifest();

  DeviceTier get tier;
  ModelInfo get sttModel;
  ModelInfo get slmModel;
  ModelInfo get ttsModel;

  /// Vietnamese TTS model (Piper VITS). Used alongside [ttsModel] for
  /// bilingual speech synthesis — Kokoro for English, Piper for Vietnamese.
  ModelInfo get ttsViModel;

  /// Lightweight SLM used as offline fallback when cloud API keys are
  /// configured. Smaller than [slmModel] to minimize download size since
  /// cloud handles the primary inference workload.
  ModelInfo get cloudFallbackSlmModel;

  int get totalDownloadSizeBytes =>
      sttModel.downloadSizeBytes +
      slmModel.downloadSizeBytes +
      ttsModel.downloadSizeBytes +
      ttsViModel.downloadSizeBytes;

  int get peakRamBytes;

  double get peakRamGb => peakRamBytes / (1024 * 1024 * 1024);

  /// Models ordered by download size ascending (TTS VI → TTS EN → STT → SLM).
  List<ModelInfo> get allModels => [ttsViModel, ttsModel, sttModel, slmModel];

  /// Models to download: always uses [cloudFallbackSlmModel] (Qwen3-0.6B)
  /// since cloud API keys are always configured.
  List<ModelInfo> modelsForDownload() {
    return [ttsViModel, ttsModel, sttModel, cloudFallbackSlmModel];
  }
}

// ---------------------------------------------------------------------------
// Tier 1: 6GB device
// ---------------------------------------------------------------------------

/// Tier 1: 6GB device — Qwen3-4B Q4_K_M + Whisper Small INT8 + Kokoro INT8
final class Tier1Manifest extends TierManifest {
  const Tier1Manifest();

  @override
  DeviceTier get tier => DeviceTier.tier1Standard;

  @override
  ModelInfo get sttModel => const ModelInfo(
        name: 'Whisper Small INT8',
        type: AiModelType.stt,
        files: [
          ModelFileEntry(
            fileName: 'small-encoder.int8.onnx',
            downloadUrl:
                'https://huggingface.co/csukuangfj/sherpa-onnx-whisper-small/resolve/main/small-encoder.int8.onnx',
            fileSizeBytes: 112 * 1024 * 1024, // ~112MB
            sha256Hash: '', // TODO: compute after first download
          ),
          ModelFileEntry(
            fileName: 'small-decoder.int8.onnx',
            downloadUrl:
                'https://huggingface.co/csukuangfj/sherpa-onnx-whisper-small/resolve/main/small-decoder.int8.onnx',
            fileSizeBytes: 262 * 1024 * 1024, // ~262MB
            sha256Hash: '', // TODO: compute after first download
          ),
          ModelFileEntry(
            fileName: 'small-tokens.txt',
            downloadUrl:
                'https://huggingface.co/csukuangfj/sherpa-onnx-whisper-small/resolve/main/small-tokens.txt',
            fileSizeBytes: 817 * 1024, // ~817KB
            sha256Hash: '', // TODO: compute after first download
          ),
          ModelFileEntry(
            fileName: 'silero_vad.onnx',
            downloadUrl:
                'https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/silero_vad.onnx',
            fileSizeBytes: 2 * 1024 * 1024, // ~2MB
            sha256Hash: '',
          ),
        ],
        requiredRamBytes: 500 * 1024 * 1024, // ~500MB
        description: 'Whisper Small INT8 — English STT via sherpa_onnx',
      );

  @override
  ModelInfo get slmModel => const ModelInfo(
        name: 'Qwen3-4B Q4_K_M',
        type: AiModelType.slm,
        files: [
          ModelFileEntry(
            fileName: 'Qwen3-4B-Q4_K_M.gguf',
            downloadUrl:
                'https://huggingface.co/Qwen/Qwen3-4B-GGUF/resolve/main/Qwen3-4B-Q4_K_M.gguf',
            fileSizeBytes: 2500 * 1024 * 1024, // ~2.5GB
            sha256Hash: '', // TODO: compute after first download
          ),
        ],
        requiredRamBytes: 3972844748, // ~3.7GB
        description: 'Qwen3-4B Q4_K_M — Bilingual Vietnamese/English SLM',
      );

  @override
  ModelInfo get ttsModel => const ModelInfo(
        name: 'Kokoro-82M INT8',
        type: AiModelType.tts,
        files: [
          ModelFileEntry(
            fileName: 'model.int8.onnx',
            downloadUrl: '',
            fileSizeBytes: 88 * 1024 * 1024, // ~88MB
            sha256Hash: '',
          ),
          ModelFileEntry(
            fileName: 'voices.bin',
            downloadUrl: '',
            fileSizeBytes: 6 * 1024 * 1024, // ~6MB
            sha256Hash: '',
          ),
          ModelFileEntry(
            fileName: 'tokens.txt',
            downloadUrl: '',
            fileSizeBytes: 1024, // ~1KB
            sha256Hash: '',
          ),
        ],
        archive: ArchiveInfo(
          downloadUrl:
              'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/kokoro-int8-en-v0_19.tar.bz2',
          fileSizeBytes: 98 * 1024 * 1024, // ~98MB compressed
          sha256Hash: '', // TODO: compute after first download
          extractedDirName: 'kokoro-int8-en-v0_19',
        ),
        requiredRamBytes: 150 * 1024 * 1024, // ~150MB
        description: 'Kokoro-82M INT8 — 11 English voices via sherpa_onnx',
      );

  @override
  ModelInfo get ttsViModel => const ModelInfo(
        name: 'Piper Vietnamese Medium',
        type: AiModelType.ttsVi,
        files: [
          ModelFileEntry(
            fileName: 'vi_VN-vais1000-medium.onnx',
            downloadUrl: '',
            fileSizeBytes: 63 * 1024 * 1024, // ~63MB
            sha256Hash: '',
          ),
          ModelFileEntry(
            fileName: 'vi_VN-vais1000-medium.onnx.json',
            downloadUrl: '',
            fileSizeBytes: 6 * 1024, // ~6KB
            sha256Hash: '',
          ),
        ],
        archive: ArchiveInfo(
          downloadUrl:
              'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-vi_VN-vais1000-medium.tar.bz2',
          fileSizeBytes: 63 * 1024 * 1024, // ~63MB compressed
          sha256Hash: '',
          extractedDirName: 'vits-piper-vi_VN-vais1000-medium',
        ),
        requiredRamBytes: 150 * 1024 * 1024, // ~150MB
        description: 'Piper vi_VN-vais1000-medium — Vietnamese TTS via sherpa_onnx',
      );

  @override
  ModelInfo get cloudFallbackSlmModel => _cloudFallbackSlm;

  @override
  int get peakRamBytes => 4133852774; // ~3.85GB (SLM + TTS coexist briefly)
}

/// Shared lightweight SLM for cloud-mode offline fallback across all tiers.
/// Source: https://huggingface.co/mradermacher/Qwen3-0.6B-GGUF
const _cloudFallbackSlm = ModelInfo(
 name: 'Qwen3-0.6B Q4_K_M',
 type: AiModelType.slm,
 files: [
 ModelFileEntry(
 fileName: 'Qwen3-0.6B.Q4_K_M.gguf',
 downloadUrl:
 'https://huggingface.co/mradermacher/Qwen3-0.6B-GGUF/resolve/main/Qwen3-0.6B.Q4_K_M.gguf',
 fileSizeBytes: 507904896, // ~484MB
 sha256Hash: '',
 ),
 ],
 requiredRamBytes: 700 * 1024 * 1024, // ~700MB
 description: 'Qwen3-0.6B Q4_K_M — Lightweight offline fallback for cloud mode',
);

// ---------------------------------------------------------------------------
// Tier 2: 8GB+ device
// ---------------------------------------------------------------------------

/// Tier 2: 8GB+ device — Qwen3-4B Q5_K_M + Whisper Small INT8 + Kokoro FP32
final class Tier2Manifest extends TierManifest {
  const Tier2Manifest();

  @override
  DeviceTier get tier => DeviceTier.tier2Optimal;

  @override
  ModelInfo get sttModel => const ModelInfo(
        name: 'Whisper Small INT8',
        type: AiModelType.stt,
        files: [
          ModelFileEntry(
            fileName: 'small-encoder.int8.onnx',
            downloadUrl:
                'https://huggingface.co/csukuangfj/sherpa-onnx-whisper-small/resolve/main/small-encoder.int8.onnx',
            fileSizeBytes: 112 * 1024 * 1024,
            sha256Hash: '',
          ),
          ModelFileEntry(
            fileName: 'small-decoder.int8.onnx',
            downloadUrl:
                'https://huggingface.co/csukuangfj/sherpa-onnx-whisper-small/resolve/main/small-decoder.int8.onnx',
            fileSizeBytes: 262 * 1024 * 1024,
            sha256Hash: '',
          ),
          ModelFileEntry(
            fileName: 'small-tokens.txt',
            downloadUrl:
                'https://huggingface.co/csukuangfj/sherpa-onnx-whisper-small/resolve/main/small-tokens.txt',
            fileSizeBytes: 817 * 1024,
            sha256Hash: '',
          ),
          ModelFileEntry(
            fileName: 'silero_vad.onnx',
            downloadUrl:
                'https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/silero_vad.onnx',
            fileSizeBytes: 2 * 1024 * 1024,
            sha256Hash: '',
          ),
        ],
        requiredRamBytes: 500 * 1024 * 1024,
        description: 'Whisper Small INT8 — English STT via sherpa_onnx',
      );

  @override
  ModelInfo get slmModel => const ModelInfo(
        name: 'Qwen3-4B Q5_K_M',
        type: AiModelType.slm,
        files: [
          ModelFileEntry(
            fileName: 'Qwen3-4B-Q5_K_M.gguf',
            downloadUrl:
                'https://huggingface.co/Qwen/Qwen3-4B-GGUF/resolve/main/Qwen3-4B-Q5_K_M.gguf',
            fileSizeBytes: 2800 * 1024 * 1024, // ~2.8GB
            sha256Hash: '',
          ),
        ],
        requiredRamBytes: 4187593113, // ~3.9GB
        description: 'Qwen3-4B Q5_K_M — Higher quality bilingual SLM',
      );

  @override
  ModelInfo get ttsModel => const ModelInfo(
        name: 'Kokoro-82M FP32',
        type: AiModelType.tts,
        files: [
          ModelFileEntry(
            fileName: 'model.onnx',
            downloadUrl: '',
            fileSizeBytes: 346 * 1024 * 1024, // ~346MB
            sha256Hash: '',
          ),
          ModelFileEntry(
            fileName: 'voices.bin',
            downloadUrl: '',
            fileSizeBytes: 6 * 1024 * 1024,
            sha256Hash: '',
          ),
          ModelFileEntry(
            fileName: 'tokens.txt',
            downloadUrl: '',
            fileSizeBytes: 1024,
            sha256Hash: '',
          ),
        ],
        archive: ArchiveInfo(
          downloadUrl:
              'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/kokoro-en-v0_19.tar.bz2',
          fileSizeBytes: 304 * 1024 * 1024, // ~304MB compressed
          sha256Hash: '',
          extractedDirName: 'kokoro-en-v0_19',
        ),
        requiredRamBytes: 150 * 1024 * 1024,
        description: 'Kokoro-82M FP32 — Higher quality 11 English voices',
      );

  @override
  ModelInfo get ttsViModel => const ModelInfo(
        name: 'Piper Vietnamese Medium',
        type: AiModelType.ttsVi,
        files: [
          ModelFileEntry(
            fileName: 'vi_VN-vais1000-medium.onnx',
            downloadUrl: '',
            fileSizeBytes: 63 * 1024 * 1024,
            sha256Hash: '',
          ),
          ModelFileEntry(
            fileName: 'vi_VN-vais1000-medium.onnx.json',
            downloadUrl: '',
            fileSizeBytes: 6 * 1024,
            sha256Hash: '',
          ),
        ],
        archive: ArchiveInfo(
          downloadUrl:
              'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-vi_VN-vais1000-medium.tar.bz2',
          fileSizeBytes: 63 * 1024 * 1024,
          sha256Hash: '',
          extractedDirName: 'vits-piper-vi_VN-vais1000-medium',
        ),
        requiredRamBytes: 150 * 1024 * 1024,
        description: 'Piper vi_VN-vais1000-medium — Vietnamese TTS via sherpa_onnx',
      );

  @override
  ModelInfo get cloudFallbackSlmModel => _cloudFallbackSlm;

  @override
  int get peakRamBytes => 4348824166; // SLM+TTS coexist
}

// ---------------------------------------------------------------------------
// Tier 3: 4GB fallback
// ---------------------------------------------------------------------------

/// Tier 3: 4GB fallback — Qwen3-0.6B Q4 + Whisper Tiny INT8 + Kokoro INT8
final class Tier3Manifest extends TierManifest {
  const Tier3Manifest();

  @override
  DeviceTier get tier => DeviceTier.tier3Basic;

  @override
  ModelInfo get sttModel => const ModelInfo(
        name: 'Whisper Tiny INT8',
        type: AiModelType.stt,
        files: [
          ModelFileEntry(
            fileName: 'tiny-encoder.int8.onnx',
            downloadUrl:
                'https://huggingface.co/csukuangfj/sherpa-onnx-whisper-tiny/resolve/main/tiny-encoder.int8.onnx',
            fileSizeBytes: 12 * 1024 * 1024, // ~12MB
            sha256Hash: '',
          ),
          ModelFileEntry(
            fileName: 'tiny-decoder.int8.onnx',
            downloadUrl:
                'https://huggingface.co/csukuangfj/sherpa-onnx-whisper-tiny/resolve/main/tiny-decoder.int8.onnx',
            fileSizeBytes: 44 * 1024 * 1024, // ~44MB
            sha256Hash: '',
          ),
          ModelFileEntry(
            fileName: 'tiny-tokens.txt',
            downloadUrl:
                'https://huggingface.co/csukuangfj/sherpa-onnx-whisper-tiny/resolve/main/tiny-tokens.txt',
            fileSizeBytes: 817 * 1024,
            sha256Hash: '',
          ),
          ModelFileEntry(
            fileName: 'silero_vad.onnx',
            downloadUrl:
                'https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/silero_vad.onnx',
            fileSizeBytes: 2 * 1024 * 1024,
            sha256Hash: '',
          ),
        ],
        requiredRamBytes: 150 * 1024 * 1024,
        description: 'Whisper Tiny INT8 — Lightweight STT',
      );

  @override
  ModelInfo get slmModel => const ModelInfo(
        name: 'Qwen3-0.6B Q4',
        type: AiModelType.slm,
        files: [
          ModelFileEntry(
            fileName: 'qwen3-0.6b-q4.gguf',
            downloadUrl: '',
            fileSizeBytes: 400 * 1024 * 1024, // ~400MB
            sha256Hash: '',
          ),
        ],
        requiredRamBytes: 700 * 1024 * 1024, // ~700MB
        description: 'Qwen3-0.6B Q4 — Compact bilingual SLM',
      );

  @override
  ModelInfo get ttsModel => const ModelInfo(
        name: 'Kokoro-82M INT8',
        type: AiModelType.tts,
        files: [
          ModelFileEntry(
            fileName: 'model.int8.onnx',
            downloadUrl: '',
            fileSizeBytes: 88 * 1024 * 1024,
            sha256Hash: '',
          ),
          ModelFileEntry(
            fileName: 'voices.bin',
            downloadUrl: '',
            fileSizeBytes: 6 * 1024 * 1024,
            sha256Hash: '',
          ),
          ModelFileEntry(
            fileName: 'tokens.txt',
            downloadUrl: '',
            fileSizeBytes: 1024,
            sha256Hash: '',
          ),
        ],
        archive: ArchiveInfo(
          downloadUrl:
              'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/kokoro-int8-en-v0_19.tar.bz2',
          fileSizeBytes: 98 * 1024 * 1024,
          sha256Hash: '',
          extractedDirName: 'kokoro-int8-en-v0_19',
        ),
        requiredRamBytes: 150 * 1024 * 1024,
        description: 'Kokoro-82M INT8 — 11 English voices',
      );

  @override
  ModelInfo get ttsViModel => const ModelInfo(
        name: 'Piper Vietnamese Medium',
        type: AiModelType.ttsVi,
        files: [
          ModelFileEntry(
            fileName: 'vi_VN-vais1000-medium.onnx',
            downloadUrl: '',
            fileSizeBytes: 63 * 1024 * 1024,
            sha256Hash: '',
          ),
          ModelFileEntry(
            fileName: 'vi_VN-vais1000-medium.onnx.json',
            downloadUrl: '',
            fileSizeBytes: 6 * 1024,
            sha256Hash: '',
          ),
        ],
        archive: ArchiveInfo(
          downloadUrl:
              'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-vi_VN-vais1000-medium.tar.bz2',
          fileSizeBytes: 63 * 1024 * 1024,
          sha256Hash: '',
          extractedDirName: 'vits-piper-vi_VN-vais1000-medium',
        ),
        requiredRamBytes: 150 * 1024 * 1024,
        description: 'Piper vi_VN-vais1000-medium — Vietnamese TTS via sherpa_onnx',
      );

  @override
  ModelInfo get cloudFallbackSlmModel => _cloudFallbackSlm;

  @override
  int get peakRamBytes => 1073741824; // ~1.0GB
}

/// Returns the Tier 2 manifest regardless of device tier.
///
/// Tier 1/3 are not tested yet — Tier 2 (8GB+ device) is used for MVP.
/// Restore the switch statement when multi-tier support is needed.
TierManifest getManifestForTier(DeviceTier tier) => const Tier2Manifest();
