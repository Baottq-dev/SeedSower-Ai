import 'dart:typed_data';

import 'package:seedsower_ai/core/constants/model_manifest.dart';
import 'package:seedsower_ai/core/utils/device_info.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/kokoro_service.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/tts_state.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/tts_repository.dart';
import 'package:seedsower_ai/features/onboarding/data/services/storage_service.dart';

/// Concrete [TtsRepository] backed by [KokoroService].
class TtsRepositoryImpl implements TtsRepository {
  TtsRepositoryImpl({
    required KokoroService kokoroService,
    required StorageService storageService,
    required DeviceTier deviceTier,
  })  : _kokoro = kokoroService,
        _storage = storageService,
        _deviceTier = deviceTier;

  final KokoroService _kokoro;
  final StorageService _storage;
  final DeviceTier _deviceTier;

  @override
  TtsState get state => _kokoro.state;

  @override
  Stream<TtsState> get stateStream => _kokoro.stateStream;

  /// Loads the Kokoro model using paths resolved from the tier manifest.
  ///
  /// TTS model is distributed as an archive. After extraction the structure is:
  ///   `<tts_dir>/<extractedDirName>/model[.int8].onnx`
  ///   `<tts_dir>/<extractedDirName>/voices.bin`
  ///   `<tts_dir>/<extractedDirName>/tokens.txt`
  ///   `<tts_dir>/<extractedDirName>/espeak-ng-data/`
  @override
  Future<void> loadModel() async {
    final manifest = getManifestForTier(_deviceTier);
    final tts = manifest.ttsModel;
    final archive = tts.archive!;
    final extractedDir = archive.extractedDirName;

    // files[0] = model, files[1] = voices, files[2] = tokens
    final modelPath = await _storage.getModelFilePath(
      AiModelType.tts,
      '$extractedDir/${tts.files[0].fileName}',
    );
    final voicesPath = await _storage.getModelFilePath(
      AiModelType.tts,
      '$extractedDir/${tts.files[1].fileName}',
    );
    final tokensPath = await _storage.getModelFilePath(
      AiModelType.tts,
      '$extractedDir/${tts.files[2].fileName}',
    );
    final ttsDir = await _storage.getModelDirectory(AiModelType.tts);
    final dataDirPath = '$ttsDir/$extractedDir/espeak-ng-data';

    await _kokoro.loadModel(
      modelPath: modelPath,
      voicesPath: voicesPath,
      tokensPath: tokensPath,
      dataDirPath: dataDirPath,
    );
  }

  @override
  Future<void> unloadModel() => _kokoro.unloadModel();

  @override
  (Float32List samples, int sampleRate) synthesize(
    String text, {
    int speakerId = 0,
    double speed = 1.0,
  }) =>
      _kokoro.synthesize(text, speakerId: speakerId, speed: speed);

  @override
  Future<String> synthesizeToFile(
    String text, {
    int speakerId = 0,
    double speed = 1.0,
    required String outputPath,
  }) =>
      _kokoro.synthesizeToFile(
        text,
        speakerId: speakerId,
        speed: speed,
        outputPath: outputPath,
      );

  @override
  int get numSpeakers => _kokoro.numSpeakers;

  @override
  int get sampleRate => _kokoro.sampleRate;

  @override
  Future<void> dispose() => _kokoro.dispose();
}
