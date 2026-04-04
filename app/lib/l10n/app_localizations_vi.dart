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
  String get ttsViModelLabel => 'Giọng nói Tiếng Việt (Piper)';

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
  String get tapAndHoldToRecord => 'Nhấn để ghi âm';

  @override
  String get stopRecording => 'Dừng ghi âm';

  @override
  String get recordingInProgress => 'Đang ghi âm… nhấn mic để dừng';

  @override
  String get aiThinking => 'Đang suy nghĩ...';

  @override
  String get aiSpeaking => 'Đang phát âm...';

  @override
  String get modelsLoading => 'Đang tải mô hình AI...';

  @override
  String get slmWarmingUp => 'Đang chuẩn bị AI — lần đầu mất 1-2 phút…';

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

  @override
  String get missionsTitle => 'Lộ trình học';

  @override
  String get missionsEmpty => 'Chưa có bài học nào. Hãy quay lại sau!';

  @override
  String get missionStart => 'Bắt đầu';

  @override
  String get missionEstimatedTime => 'Thời gian dự kiến';

  @override
  String get minutes => 'phút';

  @override
  String get missionNewWords => 'từ mới';

  @override
  String get missionComplete => 'Hoàn thành!';

  @override
  String get missionCoins => 'xu';

  @override
  String get missionTime => 'thời gian';

  @override
  String get missionScore => 'Điểm';

  @override
  String get missionContinue => 'Tiếp tục';

  @override
  String get missionNext => 'Tiếp';

  @override
  String get missionCheck => 'Kiểm tra';

  @override
  String get missionCorrect => 'Đúng rồi!';

  @override
  String get missionIncorrect => 'Chưa đúng — lần sau cố gắng hơn nhé!';

  @override
  String get missionVocabWarmup => 'Từ vựng';

  @override
  String get missionTapToFlip => 'Nhấn để xem nghĩa';

  @override
  String get missionQuiz => 'Kiểm tra';

  @override
  String get missionWritePractice => 'Luyện viết';

  @override
  String get missionRoleplay => 'Hội thoại';

  @override
  String get missionYourRole => 'Vai của bạn';

  @override
  String get missionAiRole => 'Vai của AI';

  @override
  String get missionTurns => 'Lượt nói';

  @override
  String get missionRoleplayComingSoon =>
      'Hội thoại giọng nói sẽ có trong bản cập nhật tiếp theo. Nhấn Tiếp tục để kết thúc.';

  @override
  String get farmTitle => 'Nông trại Tiếng Anh';

  @override
  String get farmCoins => 'Xu';

  @override
  String get farmStreak => 'ngày liên tiếp';

  @override
  String farmLevel(int level) {
    return 'Cấp $level';
  }

  @override
  String get farmWords => 'Từ đã học';

  @override
  String get farmMissions => 'Bài đã hoàn thành';

  @override
  String get farmMorningHarvest => 'Thu hoạch buổi sáng';

  @override
  String farmReviewWords(int count) {
    return 'Ôn $count từ';
  }

  @override
  String get farmNoReview => 'Hôm nay không có từ cần ôn!';

  @override
  String get farmStartLearning => 'Bắt đầu học';

  @override
  String get farmFreeChat => 'Trò chuyện tự do';

  @override
  String get navFarm => 'Nông trại';

  @override
  String get navMissions => 'Bài học';

  @override
  String get navChat => 'Trò chuyện';

  @override
  String get navScan => 'Scan';

  @override
  String get navProgress => 'Tiến độ';

  @override
  String get reviewTitle => 'Thu hoạch buổi sáng';

  @override
  String reviewWordsToday(int count) {
    return '$count từ cần ôn';
  }

  @override
  String get reviewTapToReveal => 'Nhấn để xem đáp án';

  @override
  String get reviewForgot => 'Quên';

  @override
  String get reviewHard => 'Khó';

  @override
  String get reviewEasy => 'Dễ';

  @override
  String get reviewComplete => 'Hoàn thành!';

  @override
  String get reviewWordsReviewed => 'Từ đã ôn';

  @override
  String get reviewAccuracy => 'Độ chính xác';

  @override
  String get reviewCoinsEarned => 'Xu nhận được';

  @override
  String get reviewEmpty => 'Hôm nay không có từ cần ôn!';

  @override
  String get vocabularyTitle => 'Từ của tôi';

  @override
  String get vocabularyEmpty =>
      'Chưa có từ nào. Hoàn thành bài học để bắt đầu!';

  @override
  String get scanTitle => 'Scan để học';

  @override
  String get scanInstructions => 'Hướng camera vào chữ tiếng Anh';

  @override
  String get scanCapture => 'Chụp';

  @override
  String get scanProcessing => 'Đang đọc chữ...';

  @override
  String get scanNoText => 'Không tìm thấy chữ. Hãy thử lại.';

  @override
  String get scanResultTitle => 'Từ tìm thấy';

  @override
  String get scanLearnWords => 'Học các từ này';

  @override
  String get scanStartConversation => 'Luyện tập với AI';

  @override
  String get unitGreetings => 'Chào hỏi & Tự giới thiệu';

  @override
  String get unitShopping => 'Số đếm & Mua sắm';

  @override
  String get unitFamily => 'Gia đình & Nhà ở';

  @override
  String get unitFood => 'Đồ ăn & Nhà hàng';

  @override
  String get unitDirections => 'Chỉ đường & Địa điểm';

  @override
  String get missionHelloVisitor => 'Chào khách du lịch!';

  @override
  String get missionAboutMe => 'Giới thiệu bản thân';

  @override
  String get missionBuyVegetables => 'Mua rau ở chợ';

  @override
  String get missionMoneyExchange => 'Đổi tiền cho khách';

  @override
  String get missionIntroduceFamily => 'Gia đình tôi';

  @override
  String get missionDescribeHome => 'Ngôi nhà của tôi';

  @override
  String get missionOrderFood => 'Gọi món Việt Nam';

  @override
  String get missionExplainFood => 'Giải thích ẩm thực Việt';

  @override
  String get missionGiveDirections => 'Chỉ đường cho khách';

  @override
  String get missionTouristSpots => 'Địa điểm du lịch';

  @override
  String get memorySettingsTitle => 'Bộ nhớ học tập';

  @override
  String get memoryProfileSection => 'Hồ sơ';

  @override
  String get memoryDisplayName => 'Tên hiển thị (tùy chọn)';

  @override
  String get memoryDisplayNameHint => 'Tên bạn (chỉ bạn thấy)';

  @override
  String get memoryPrivacyNote =>
      'Tên chỉ lưu trên thiết bị này, giúp AI cá nhân hóa bài học.';

  @override
  String get memoryClearAll => 'Xóa toàn bộ bộ nhớ';

  @override
  String get memoryClearConfirmTitle => 'Xóa bộ nhớ?';

  @override
  String get memoryClearConfirmMessage =>
      'Thao tác này sẽ xóa hồ sơ, lịch sử lỗi và phiên học. Không thể hoàn tác.';

  @override
  String get memoryClearConfirmYes => 'Xóa';

  @override
  String get memoryClearSuccess => 'Đã xóa bộ nhớ.';

  @override
  String get memoryErrorHistory => 'Lịch sử lỗi';

  @override
  String get memoryErrorEmpty => 'Chưa ghi nhận lỗi nào.';

  @override
  String get memoryRecentSessions => 'Phiên gần đây';

  @override
  String get memorySessionEmpty => 'Chưa có phiên nào.';

  @override
  String get memorySessionFreeChat => 'Trò chuyện tự do';

  @override
  String get memorySessionMission => 'Nhiệm vụ';

  @override
  String get memorySessionScan => 'Quét';

  @override
  String memorySessionTurns(int count) {
    return '$count lượt';
  }

  @override
  String get memorySaved => 'Đã lưu';

  @override
  String get chatHistoryTitle => 'Lịch sử chat';

  @override
  String get chatNewSession => 'Chat mới';

  @override
  String get chatHistoryEmpty => 'Chưa có đoạn chat nào';

  @override
  String get chatHistoryToday => 'Hôm nay';

  @override
  String get chatHistoryYesterday => 'Hôm qua';

  @override
  String get chatHistoryEarlier => 'Trước đó';

  @override
  String get chatSessionRename => 'Đổi tên';

  @override
  String get chatSessionDelete => 'Xóa';

  @override
  String get chatSessionRenameTitle => 'Đổi tên đoạn chat';

  @override
  String get chatSessionRenameHint => 'Nhập tên đoạn chat';

  @override
  String get chatSessionDeleteTitle => 'Xóa đoạn chat?';

  @override
  String get chatSessionDeleteMessage =>
      'Đoạn chat này và toàn bộ tin nhắn sẽ bị xóa vĩnh viễn.';

  @override
  String get save => 'Lưu';

  @override
  String get noSpeechDetected => 'Không phát hiện giọng nói. Thử lại nhé!';

  @override
  String get aiHeard => 'AI nghe:';

  @override
  String get pronunciationHint => 'Mẹo phát âm';

  @override
  String get analyzingPhoto => 'Đang phân tích ảnh...';

  @override
  String get takePhoto => 'Chụp ảnh';

  @override
  String get chooseFromGallery => 'Chọn từ thư viện';

  @override
  String get preTaskTitle => 'Chuẩn bị';

  @override
  String get preTaskStartButton => 'Bắt đầu học';

  @override
  String get preTaskTodayGoal => 'Tình huống hôm nay';

  @override
  String get preTaskGoalLabel => 'Em sẽ học';

  @override
  String get preTaskKeyStructure => 'Cấu trúc chính';

  @override
  String get languageFocusTitle => 'Ngữ pháp bài học';

  @override
  String get languageFocusContinue => 'Hiểu rồi, luyện viết';

  @override
  String get languageFocusCommonMistake => 'Lỗi hay gặp';

  @override
  String get languageFocusSeeAll => 'Xem đáp án đúng';

  @override
  String get listenAndRead => 'Nghe và đọc';

  @override
  String get listenPlay => 'Phát âm thanh';

  @override
  String get listenReady => 'Đã hiểu, trả lời câu hỏi';

  @override
  String get missionExitTitle => 'Thoát bài học?';

  @override
  String get missionExitMessage =>
      'Tiến độ hoạt động hiện tại sẽ không được lưu.';

  @override
  String get missionExitConfirm => 'Thoát';
}
