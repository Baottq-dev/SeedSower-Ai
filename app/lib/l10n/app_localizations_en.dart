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

  @override
  String get ttsViModelLabel => 'Vietnamese TTS (Piper)';

  @override
  String get micPermissionTitle => 'Microphone Access';

  @override
  String get micPermissionMessage =>
      'The app needs microphone access to hear you speak English.';

  @override
  String get micPermissionDenied =>
      'Microphone permission denied. Go to Settings → App Permissions → Microphone.';

  @override
  String get micPermissionGrant => 'Allow';

  @override
  String get recordingListening => 'Listening...';

  @override
  String get recordingProcessing => 'Processing speech...';

  @override
  String get recordingEmpty => 'No speech detected. Please try again.';

  @override
  String get sttModelLoading => 'Loading speech recognition...';

  @override
  String get sttModelReady => 'Ready to listen';

  @override
  String get sttError => 'Speech recognition failed. Try again.';

  @override
  String get textInputFallback => 'Type instead';

  @override
  String get chatTitle => 'English Conversation';

  @override
  String get chatWelcome => 'Hi! Say or type something in English.';

  @override
  String get typeMessage => 'Type a message...';

  @override
  String get tapAndHoldToRecord => 'Tap to record';

  @override
  String get stopRecording => 'Stop recording';

  @override
  String get recordingInProgress => 'Recording… tap mic to stop';

  @override
  String get aiThinking => 'Thinking...';

  @override
  String get aiSpeaking => 'Speaking...';

  @override
  String get modelsLoading => 'Loading AI models...';

  @override
  String get slmWarmingUp => 'Preparing AI — first load takes 1-2 min…';

  @override
  String get playAudio => 'Play audio';

  @override
  String get injectionBlocked => 'Please ask an English learning question!';

  @override
  String get contentFiltered => 'Inappropriate content was filtered.';

  @override
  String get conversationReset => 'Conversation history cleared.';

  @override
  String get startConversation => 'Start Conversation';

  @override
  String get freeChatMode => 'Free Chat';

  @override
  String get grammarMode => 'Grammar Correction';

  @override
  String get vocabMode => 'Vocabulary';

  @override
  String get resetTitle => 'Reset';

  @override
  String get resetConfirmMessage => 'Clear conversation history?';

  @override
  String get cancel => 'Cancel';

  @override
  String get reset => 'Reset';

  @override
  String get filteredFallback =>
      'I can help you practice English! What would you like to learn?';

  @override
  String get pageNotFound => 'Page not found';

  @override
  String get noConnectionError =>
      'No internet connection. Please check your Wi-Fi and try again.';

  @override
  String get missionsTitle => 'Learning Path';

  @override
  String get missionsEmpty => 'No missions available yet. Check back soon!';

  @override
  String get missionStart => 'Start Mission';

  @override
  String get missionEstimatedTime => 'Estimated time';

  @override
  String get minutes => 'min';

  @override
  String get missionNewWords => 'new words';

  @override
  String get missionComplete => 'Mission Complete!';

  @override
  String get missionCoins => 'coins';

  @override
  String get missionTime => 'time';

  @override
  String get missionScore => 'Score';

  @override
  String get missionContinue => 'Continue';

  @override
  String get missionNext => 'Next';

  @override
  String get missionCheck => 'Check';

  @override
  String get missionCorrect => 'Correct!';

  @override
  String get missionIncorrect => 'Not quite — try again next time!';

  @override
  String get missionVocabWarmup => 'Vocabulary';

  @override
  String get missionTapToFlip => 'Tap to see meaning';

  @override
  String get missionQuiz => 'Quiz';

  @override
  String get missionWritePractice => 'Writing Practice';

  @override
  String get missionRoleplay => 'Roleplay';

  @override
  String get missionYourRole => 'Your role';

  @override
  String get missionAiRole => 'AI role';

  @override
  String get missionTurns => 'Turns';

  @override
  String get missionRoleplayComingSoon =>
      'Voice roleplay will be available in the next update. Tap Continue to finish.';

  @override
  String get farmTitle => 'English Farm';

  @override
  String get farmCoins => 'Coins';

  @override
  String get farmStreak => 'day streak';

  @override
  String farmLevel(int level) {
    return 'Level $level';
  }

  @override
  String get farmWords => 'Words learned';

  @override
  String get farmMissions => 'Missions done';

  @override
  String get farmMorningHarvest => 'Morning Harvest';

  @override
  String farmReviewWords(int count) {
    return 'Review $count words';
  }

  @override
  String get farmNoReview => 'No words to review today!';

  @override
  String get farmStartLearning => 'Start Learning';

  @override
  String get farmFreeChat => 'Free Chat';

  @override
  String get navFarm => 'Farm';

  @override
  String get navMissions => 'Missions';

  @override
  String get navChat => 'Chat';

  @override
  String get navScan => 'Scan';

  @override
  String get navProgress => 'Progress';

  @override
  String get reviewTitle => 'Morning Harvest';

  @override
  String reviewWordsToday(int count) {
    return '$count words to review';
  }

  @override
  String get reviewTapToReveal => 'Tap to reveal';

  @override
  String get reviewForgot => 'Forgot';

  @override
  String get reviewHard => 'Hard';

  @override
  String get reviewEasy => 'Easy';

  @override
  String get reviewComplete => 'Harvest Complete!';

  @override
  String get reviewWordsReviewed => 'Words reviewed';

  @override
  String get reviewAccuracy => 'Accuracy';

  @override
  String get reviewCoinsEarned => 'Coins earned';

  @override
  String get reviewEmpty => 'No words to review today!';

  @override
  String get vocabularyTitle => 'My Words';

  @override
  String get vocabularyEmpty =>
      'No words yet. Complete a mission to start learning!';

  @override
  String get scanTitle => 'Scan to Learn';

  @override
  String get scanInstructions => 'Point your camera at English text';

  @override
  String get scanCapture => 'Capture';

  @override
  String get scanProcessing => 'Reading text...';

  @override
  String get scanNoText => 'No text found. Try again.';

  @override
  String get scanResultTitle => 'Words Found';

  @override
  String get scanLearnWords => 'Learn These Words';

  @override
  String get scanStartConversation => 'Practice with AI';

  @override
  String get unitGreetings => 'Greetings & Introductions';

  @override
  String get unitShopping => 'Numbers & Shopping';

  @override
  String get unitFamily => 'Family & Home';

  @override
  String get unitFood => 'Food & Restaurant';

  @override
  String get unitDirections => 'Directions & Places';

  @override
  String get missionHelloVisitor => 'Hello, Visitor!';

  @override
  String get missionAboutMe => 'All About Me';

  @override
  String get missionBuyVegetables => 'Buying Vegetables';

  @override
  String get missionMoneyExchange => 'Money Exchange';

  @override
  String get missionIntroduceFamily => 'My Family';

  @override
  String get missionDescribeHome => 'Our Home';

  @override
  String get missionOrderFood => 'Order Vietnamese Food';

  @override
  String get missionExplainFood => 'Vietnamese Food Explained';

  @override
  String get missionGiveDirections => 'Give Directions';

  @override
  String get missionTouristSpots => 'Tourist Spots';

  @override
  String get memorySettingsTitle => 'Learning Memory';

  @override
  String get memoryProfileSection => 'Profile';

  @override
  String get memoryDisplayName => 'Display Name (optional)';

  @override
  String get memoryDisplayNameHint => 'Your name (seen only by you)';

  @override
  String get memoryPrivacyNote =>
      'Your name is stored on this device only and helps the AI personalize lessons.';

  @override
  String get memoryClearAll => 'Clear All Memory';

  @override
  String get memoryClearConfirmTitle => 'Clear Memory?';

  @override
  String get memoryClearConfirmMessage =>
      'This will delete your learning profile, error history, and session records. This cannot be undone.';

  @override
  String get memoryClearConfirmYes => 'Clear';

  @override
  String get memoryClearSuccess => 'Memory cleared.';

  @override
  String get memoryErrorHistory => 'Error History';

  @override
  String get memoryErrorEmpty => 'No errors recorded yet.';

  @override
  String get memoryRecentSessions => 'Recent Sessions';

  @override
  String get memorySessionEmpty => 'No sessions recorded yet.';

  @override
  String get memorySessionFreeChat => 'Free Chat';

  @override
  String get memorySessionMission => 'Mission';

  @override
  String get memorySessionScan => 'Scan';

  @override
  String memorySessionTurns(int count) {
    return '$count turns';
  }

  @override
  String get memorySaved => 'Saved';

  @override
  String get chatHistoryTitle => 'Chat History';

  @override
  String get chatNewSession => 'New Chat';

  @override
  String get chatHistoryEmpty => 'No previous chats';

  @override
  String get chatHistoryToday => 'Today';

  @override
  String get chatHistoryYesterday => 'Yesterday';

  @override
  String get chatHistoryEarlier => 'Earlier';

  @override
  String get chatSessionRename => 'Rename';

  @override
  String get chatSessionDelete => 'Delete';

  @override
  String get chatSessionRenameTitle => 'Rename chat';

  @override
  String get chatSessionRenameHint => 'Enter chat name';

  @override
  String get chatSessionDeleteTitle => 'Delete chat?';

  @override
  String get chatSessionDeleteMessage =>
      'This chat and all its messages will be permanently deleted.';

  @override
  String get save => 'Save';

  @override
  String get noSpeechDetected => 'No speech detected. Try again!';

  @override
  String get aiHeard => 'AI heard:';

  @override
  String get pronunciationHint => 'Pronunciation tip';

  @override
  String get analyzingPhoto => 'Analyzing photo...';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get preTaskTitle => 'Get Ready';

  @override
  String get preTaskStartButton => 'Start Learning';

  @override
  String get preTaskTodayGoal => 'Today\'s scenario';

  @override
  String get preTaskGoalLabel => 'You will learn';

  @override
  String get preTaskKeyStructure => 'Key structure';

  @override
  String get languageFocusTitle => 'Grammar Focus';

  @override
  String get languageFocusContinue => 'Got it, let\'s write';

  @override
  String get languageFocusCommonMistake => 'Common mistake';

  @override
  String get languageFocusSeeAll => 'See correct form';

  @override
  String get listenAndRead => 'Listen & Read';

  @override
  String get listenPlay => 'Play audio';

  @override
  String get listenReady => 'Got it, answer questions';

  @override
  String get missionExitTitle => 'Quit mission?';

  @override
  String get missionExitMessage =>
      'Your progress in this activity will not be saved.';

  @override
  String get missionExitConfirm => 'Quit';
}
