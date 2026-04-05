/// Sealed failure hierarchy for exhaustive error handling.
///
/// Use pattern matching (switch expressions) to handle all cases.
sealed class Failure {
  const Failure({required this.message, this.details});

  final String message;
  final String? details;

  @override
  String toString() => 'Failure($message${details != null ? ', $details' : ''})';
}

// -- Device failures --

sealed class DeviceFailure extends Failure {
  const DeviceFailure({required super.message, super.details});
}

final class UnsupportedDevice extends DeviceFailure {
  const UnsupportedDevice({required this.totalRamBytes})
      : super(message: 'Device RAM too low');

  final int totalRamBytes;
}

final class InsufficientRam extends DeviceFailure {
  const InsufficientRam({
    required this.requiredBytes,
    required this.availableBytes,
  }) : super(message: 'Insufficient RAM');

  final int requiredBytes;
  final int availableBytes;
}

// -- Model failures --

sealed class ModelFailure extends Failure {
  const ModelFailure({required super.message, super.details});
}

final class ModelNotFound extends ModelFailure {
  const ModelNotFound({required this.modelName})
      : super(message: 'Model not found');

  final String modelName;
}

final class ModelCorrupted extends ModelFailure {
  const ModelCorrupted({
    required this.modelName,
    required this.expectedHash,
    required this.actualHash,
  }) : super(message: 'Model file corrupted');

  final String modelName;
  final String expectedHash;
  final String actualHash;
}

final class ModelLoadFailed extends ModelFailure {
  const ModelLoadFailed({
    required this.modelName,
    required String error,
  }) : super(message: 'Model load failed', details: error);

  final String modelName;
}

// -- Network failures --

sealed class NetworkFailure extends Failure {
  const NetworkFailure({required super.message, super.details});
}

final class NoConnection extends NetworkFailure {
  const NoConnection() : super(message: 'No internet connection');
}

final class NetworkTimeout extends NetworkFailure {
  const NetworkTimeout() : super(message: 'Connection timed out');
}

final class DownloadFailed extends NetworkFailure {
  const DownloadFailed({required this.url, this.statusCode})
      : super(message: 'Download failed');

  final String url;
  final int? statusCode;
}

final class ApiRateLimited extends NetworkFailure {
  const ApiRateLimited({this.retryAfterSeconds})
      : super(message: 'API rate limited');

  final int? retryAfterSeconds;
}

final class ApiAuthFailed extends NetworkFailure {
  const ApiAuthFailed({required this.providerName})
      : super(message: 'API authentication failed');

  final String providerName;
}

final class AllProvidersExhausted extends NetworkFailure {
  const AllProvidersExhausted()
      : super(message: 'All cloud providers rate limited');
}

// -- Storage failures --

sealed class StorageFailure extends Failure {
  const StorageFailure({required super.message, super.details});
}

final class InsufficientStorage extends StorageFailure {
  const InsufficientStorage({
    required this.requiredBytes,
    required this.availableBytes,
  }) : super(message: 'Insufficient storage');

  final int requiredBytes;
  final int availableBytes;
}

final class StorageReadFailed extends StorageFailure {
  const StorageReadFailed({required this.path})
      : super(message: 'Failed to read file');

  final String path;
}

final class StorageWriteFailed extends StorageFailure {
  const StorageWriteFailed({required this.path})
      : super(message: 'Failed to write file');

  final String path;
}

// -- Pipeline failures --

sealed class PipelineFailure extends Failure {
  const PipelineFailure({required super.message, super.details});
}

final class SttFailed extends PipelineFailure {
  const SttFailed({required String error})
      : super(message: 'Speech-to-text failed', details: error);
}

final class SlmFailed extends PipelineFailure {
  const SlmFailed({required String error})
      : super(message: 'Language model failed', details: error);
}

final class TtsFailed extends PipelineFailure {
  const TtsFailed({required String error})
      : super(message: 'Text-to-speech failed', details: error);
}

final class VisionFailed extends PipelineFailure {
  const VisionFailed({required String error})
      : super(message: 'Image analysis failed', details: error);
}

final class PipelineTimeout extends PipelineFailure {
  const PipelineTimeout({required this.phase, required this.duration})
      : super(message: 'Pipeline timeout');

  final String phase;
  final Duration duration;
}

// -- Mission failures --

sealed class MissionFailure extends Failure {
  const MissionFailure({required super.message, super.details});
}

final class MissionNotFound extends MissionFailure {
  const MissionNotFound({required this.missionId})
      : super(message: 'Mission not found');

  final String missionId;
}

final class MissionContentCorrupted extends MissionFailure {
  const MissionContentCorrupted({required this.missionId})
      : super(message: 'Mission content corrupted');

  final String missionId;
}

final class MissionLocked extends MissionFailure {
  const MissionLocked({required this.missionId})
      : super(message: 'Mission is locked');

  final String missionId;
}
