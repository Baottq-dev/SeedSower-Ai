// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SeedSower AI';

  @override
  String get homeTitle => 'English Farm';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get deviceInfoTitle => 'Device Information';

  @override
  String deviceTierLabel(String tier) {
    return 'Device Tier: $tier';
  }

  @override
  String totalRamLabel(String ram) {
    return 'Total RAM: $ram GB';
  }

  @override
  String availableRamLabel(String ram) {
    return 'Available RAM: $ram GB';
  }

  @override
  String get tier1Name => 'Standard (6GB)';

  @override
  String get tier2Name => 'Optimal (8GB)';

  @override
  String get tier3Name => 'Basic (4GB)';

  @override
  String get tierUnsupported => 'Unsupported Device';

  @override
  String get modelListTitle => 'AI Models for this device';

  @override
  String modelName(String name) {
    return 'Model: $name';
  }

  @override
  String modelSize(String size) {
    return 'Size: $size MB';
  }

  @override
  String totalDownloadSize(String size) {
    return 'Total download: $size MB';
  }

  @override
  String peakRam(String ram) {
    return 'Peak RAM usage: $ram GB';
  }

  @override
  String get languageLabel => 'Language';

  @override
  String get loading => 'Loading...';

  @override
  String get errorGeneric => 'Something went wrong';

  @override
  String get retry => 'Retry';

  @override
  String get deviceWarningUnsupported =>
      'This device does not have enough RAM to run AI models.';

  @override
  String get downloadTitle => 'Download AI Models';

  @override
  String get downloadExplanation =>
      'The app needs to download AI models for offline use. This requires a stable internet connection.';

  @override
  String storageRequired(String size) {
    return 'Required: $size';
  }

  @override
  String storageAvailable(String size) {
    return 'Available: $size';
  }

  @override
  String storageInsufficient(String size) {
    return 'Not enough storage. Need $size more.';
  }

  @override
  String get wifiConnected => 'Connected';

  @override
  String get wifiNotConnected => 'No internet connection';

  @override
  String get startDownload => 'Start Download';

  @override
  String get downloading => 'Downloading...';

  @override
  String get pauseDownload => 'Pause';

  @override
  String get skipDownload => 'Skip';

  @override
  String get skipDownloadConfirm =>
      'Skip model download? The app will only work in text mode without AI voice features.';

  @override
  String get skipDownloadYes => 'Skip';

  @override
  String get skipDownloadNo => 'Cancel';

  @override
  String get modelStatusWaiting => 'Waiting';

  @override
  String get modelStatusDownloading => 'Downloading';

  @override
  String get modelStatusVerifying => 'Verifying...';

  @override
  String get modelStatusExtracting => 'Extracting...';

  @override
  String get modelStatusComplete => 'Complete';

  @override
  String get modelStatusFailed => 'Failed';

  @override
  String downloadSpeed(String speed) {
    return '$speed';
  }

  @override
  String downloadProgress(String downloaded, String total) {
    return '$downloaded/$total MB';
  }

  @override
  String downloadEta(String eta) {
    return '$eta remaining';
  }

  @override
  String get downloadAllComplete => 'All models downloaded successfully!';

  @override
  String get downloadRetrying => 'Retrying...';

  @override
  String get downloadCorrupted => 'File corrupted. Re-downloading...';

  @override
  String get downloadContinue => 'Continue';

  @override
  String get sttModelLabel => 'Speech Recognition (STT)';

  @override
  String get slmModelLabel => 'Language Model (SLM)';

  @override
  String get ttsModelLabel => 'Text to Speech (TTS)';
}
