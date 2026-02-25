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
}
