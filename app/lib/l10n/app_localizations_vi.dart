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

  @override
  String get micPermissionTitle => 'Quyền truy cập Microphone';

  @override
  String get micPermissionMessage =>
      'Ứng dụng cần truy cập microphone để nghe bạn nói tiếng Anh.';

  @override
  String get micPermissionDenied =>
      'Không có quyền microphone. Vào Cài đặt → Quyền ứng dụng → Microphone.';

  @override
  String get micPermissionGrant => 'Cho phép';

  @override
  String get recordingListening => 'Đang nghe...';

  @override
  String get recordingProcessing => 'Đang xử lý giọng nói...';

  @override
  String get recordingEmpty => 'Không nhận được giọng nói. Hãy thử lại.';

  @override
  String get sttModelLoading => 'Đang tải nhận dạng giọng nói...';

  @override
  String get sttModelReady => 'Sẵn sàng nghe';

  @override
  String get sttError => 'Nhận dạng giọng nói thất bại. Thử lại.';

  @override
  String get textInputFallback => 'Nhập văn bản';

  @override
  String get chatTitle => 'Trò chuyện Tiếng Anh';

  @override
  String get chatWelcome => 'Chào bạn! Hãy nói hoặc gõ tiếng Anh nhé.';

  @override
  String get typeMessage => 'Nhập tin nhắn...';

  @override
  String get tapAndHoldToRecord => 'Nhấn giữ để ghi âm';

  @override
  String get aiThinking => 'Đang suy nghĩ...';

  @override
  String get aiSpeaking => 'Đang phát âm...';

  @override
  String get modelsLoading => 'Đang tải mô hình AI...';

  @override
  String get playAudio => 'Phát âm thanh';

  @override
  String get injectionBlocked =>
      'Hãy hỏi câu hỏi liên quan đến học tiếng Anh nhé!';

  @override
  String get contentFiltered => 'Tin nhắn không phù hợp đã bị lọc.';

  @override
  String get conversationReset => 'Đã xóa lịch sử trò chuyện.';

  @override
  String get startConversation => 'Bắt đầu trò chuyện';

  @override
  String get freeChatMode => 'Trò chuyện tự do';

  @override
  String get grammarMode => 'Sửa ngữ pháp';

  @override
  String get vocabMode => 'Học từ vựng';

  @override
  String get resetTitle => 'Đặt lại';

  @override
  String get resetConfirmMessage => 'Xóa lịch sử trò chuyện?';

  @override
  String get cancel => 'Hủy';

  @override
  String get reset => 'Đặt lại';

  @override
  String get filteredFallback =>
      'Tôi có thể giúp bạn luyện tiếng Anh! Bạn muốn học gì?';

  @override
  String get pageNotFound => 'Không tìm thấy trang';

  @override
  String get noConnectionError =>
      'Không có kết nối internet. Vui lòng kiểm tra Wi-Fi và thử lại.';
}
