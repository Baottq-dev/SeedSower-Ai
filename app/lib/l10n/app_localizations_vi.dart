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

  @override
  String get downloadTitle => 'Tải mô hình AI';

  @override
  String get downloadExplanation =>
      'Ứng dụng cần tải mô hình AI để hoạt động ngoại tuyến. Cần kết nối internet ổn định.';

  @override
  String storageRequired(String size) {
    return 'Cần: $size';
  }

  @override
  String storageAvailable(String size) {
    return 'Trống: $size';
  }

  @override
  String storageInsufficient(String size) {
    return 'Không đủ bộ nhớ. Cần thêm $size.';
  }

  @override
  String get wifiConnected => 'Đã kết nối';

  @override
  String get wifiNotConnected => 'Không có kết nối internet';

  @override
  String get startDownload => 'Bắt đầu tải';

  @override
  String get downloading => 'Đang tải...';

  @override
  String get pauseDownload => 'Tạm dừng';

  @override
  String get skipDownload => 'Bỏ qua';

  @override
  String get skipDownloadConfirm =>
      'Bỏ qua tải mô hình? Ứng dụng chỉ hoạt động ở chế độ văn bản, không có tính năng giọng nói AI.';

  @override
  String get skipDownloadYes => 'Bỏ qua';

  @override
  String get skipDownloadNo => 'Hủy';

  @override
  String get modelStatusWaiting => 'Chờ tải';

  @override
  String get modelStatusDownloading => 'Đang tải';

  @override
  String get modelStatusVerifying => 'Đang xác minh...';

  @override
  String get modelStatusExtracting => 'Đang giải nén...';

  @override
  String get modelStatusComplete => 'Hoàn tất';

  @override
  String get modelStatusFailed => 'Thất bại';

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
    return 'Còn $eta';
  }

  @override
  String get downloadAllComplete => 'Tất cả mô hình đã tải thành công!';

  @override
  String get downloadRetrying => 'Đang thử lại...';

  @override
  String get downloadCorrupted => 'Tập tin bị lỗi. Đang tải lại...';

  @override
  String get downloadContinue => 'Tiếp tục';

  @override
  String get sttModelLabel => 'Nhận dạng giọng nói (STT)';

  @override
  String get slmModelLabel => 'Mô hình ngôn ngữ (SLM)';

  @override
  String get ttsModelLabel => 'Chuyển văn bản thành giọng nói (TTS)';
}
