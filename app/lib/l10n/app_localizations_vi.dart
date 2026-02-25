// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'SeedSower AI';

  @override
  String get homeTitle => 'Nông trại Tiếng Anh';

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get deviceInfoTitle => 'Thông tin thiết bị';

  @override
  String deviceTierLabel(String tier) {
    return 'Phân loại thiết bị: $tier';
  }

  @override
  String totalRamLabel(String ram) {
    return 'RAM tổng: $ram GB';
  }

  @override
  String availableRamLabel(String ram) {
    return 'RAM khả dụng: $ram GB';
  }

  @override
  String get tier1Name => 'Tiêu chuẩn (6GB)';

  @override
  String get tier2Name => 'Tối ưu (8GB)';

  @override
  String get tier3Name => 'Cơ bản (4GB)';

  @override
  String get tierUnsupported => 'Thiết bị không hỗ trợ';

  @override
  String get modelListTitle => 'Mô hình AI cho thiết bị này';

  @override
  String modelName(String name) {
    return 'Mô hình: $name';
  }

  @override
  String modelSize(String size) {
    return 'Dung lượng: $size MB';
  }

  @override
  String totalDownloadSize(String size) {
    return 'Tổng tải về: $size MB';
  }

  @override
  String peakRam(String ram) {
    return 'RAM tối đa sử dụng: $ram GB';
  }

  @override
  String get languageLabel => 'Ngôn ngữ';

  @override
  String get loading => 'Đang tải...';

  @override
  String get errorGeneric => 'Đã xảy ra lỗi';

  @override
  String get retry => 'Thử lại';

  @override
  String get deviceWarningUnsupported =>
      'Thiết bị này không đủ RAM để chạy mô hình AI.';
}
