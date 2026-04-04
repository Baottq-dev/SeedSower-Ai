import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'SeedSower AI'**
  String get appTitle;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'English Farm'**
  String get homeTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @deviceInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Device Information'**
  String get deviceInfoTitle;

  /// No description provided for @deviceTierLabel.
  ///
  /// In en, this message translates to:
  /// **'Device Tier: {tier}'**
  String deviceTierLabel(String tier);

  /// No description provided for @totalRamLabel.
  ///
  /// In en, this message translates to:
  /// **'Total RAM: {ram} GB'**
  String totalRamLabel(String ram);

  /// No description provided for @availableRamLabel.
  ///
  /// In en, this message translates to:
  /// **'Available RAM: {ram} GB'**
  String availableRamLabel(String ram);

  /// No description provided for @tier1Name.
  ///
  /// In en, this message translates to:
  /// **'Standard (6GB)'**
  String get tier1Name;

  /// No description provided for @tier2Name.
  ///
  /// In en, this message translates to:
  /// **'Optimal (8GB)'**
  String get tier2Name;

  /// No description provided for @tier3Name.
  ///
  /// In en, this message translates to:
  /// **'Basic (4GB)'**
  String get tier3Name;

  /// No description provided for @tierUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Unsupported Device'**
  String get tierUnsupported;

  /// No description provided for @modelListTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Models for this device'**
  String get modelListTitle;

  /// No description provided for @modelName.
  ///
  /// In en, this message translates to:
  /// **'Model: {name}'**
  String modelName(String name);

  /// No description provided for @modelSize.
  ///
  /// In en, this message translates to:
  /// **'Size: {size} MB'**
  String modelSize(String size);

  /// No description provided for @totalDownloadSize.
  ///
  /// In en, this message translates to:
  /// **'Total download: {size} MB'**
  String totalDownloadSize(String size);

  /// No description provided for @peakRam.
  ///
  /// In en, this message translates to:
  /// **'Peak RAM usage: {ram} GB'**
  String peakRam(String ram);

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGeneric;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @deviceWarningUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This device does not have enough RAM to run AI models.'**
  String get deviceWarningUnsupported;

  /// No description provided for @downloadTitle.
  ///
  /// In en, this message translates to:
  /// **'Download AI Models'**
  String get downloadTitle;

  /// No description provided for @downloadExplanation.
  ///
  /// In en, this message translates to:
  /// **'The app needs to download AI models for offline use. This requires a stable internet connection.'**
  String get downloadExplanation;

  /// No description provided for @storageRequired.
  ///
  /// In en, this message translates to:
  /// **'Required: {size}'**
  String storageRequired(String size);

  /// No description provided for @storageAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available: {size}'**
  String storageAvailable(String size);

  /// No description provided for @storageInsufficient.
  ///
  /// In en, this message translates to:
  /// **'Not enough storage. Need {size} more.'**
  String storageInsufficient(String size);

  /// No description provided for @wifiConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get wifiConnected;

  /// No description provided for @wifiNotConnected.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get wifiNotConnected;

  /// No description provided for @startDownload.
  ///
  /// In en, this message translates to:
  /// **'Start Download'**
  String get startDownload;

  /// No description provided for @downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get downloading;

  /// No description provided for @pauseDownload.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseDownload;

  /// No description provided for @skipDownload.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipDownload;

  /// No description provided for @skipDownloadConfirm.
  ///
  /// In en, this message translates to:
  /// **'Skip model download? The app will only work in text mode without AI voice features.'**
  String get skipDownloadConfirm;

  /// No description provided for @skipDownloadYes.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipDownloadYes;

  /// No description provided for @skipDownloadNo.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get skipDownloadNo;

  /// No description provided for @modelStatusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get modelStatusWaiting;

  /// No description provided for @modelStatusDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get modelStatusDownloading;

  /// No description provided for @modelStatusVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying...'**
  String get modelStatusVerifying;

  /// No description provided for @modelStatusExtracting.
  ///
  /// In en, this message translates to:
  /// **'Extracting...'**
  String get modelStatusExtracting;

  /// No description provided for @modelStatusComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get modelStatusComplete;

  /// No description provided for @modelStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get modelStatusFailed;

  /// No description provided for @downloadSpeed.
  ///
  /// In en, this message translates to:
  /// **'{speed}'**
  String downloadSpeed(String speed);

  /// No description provided for @downloadProgress.
  ///
  /// In en, this message translates to:
  /// **'{downloaded}/{total} MB'**
  String downloadProgress(String downloaded, String total);

  /// No description provided for @downloadEta.
  ///
  /// In en, this message translates to:
  /// **'{eta} remaining'**
  String downloadEta(String eta);

  /// No description provided for @downloadAllComplete.
  ///
  /// In en, this message translates to:
  /// **'All models downloaded successfully!'**
  String get downloadAllComplete;

  /// No description provided for @downloadRetrying.
  ///
  /// In en, this message translates to:
  /// **'Retrying...'**
  String get downloadRetrying;

  /// No description provided for @downloadCorrupted.
  ///
  /// In en, this message translates to:
  /// **'File corrupted. Re-downloading...'**
  String get downloadCorrupted;

  /// No description provided for @downloadContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get downloadContinue;

  /// No description provided for @sttModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Speech Recognition (STT)'**
  String get sttModelLabel;

  /// No description provided for @slmModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Language Model (SLM)'**
  String get slmModelLabel;

  /// No description provided for @ttsModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Text to Speech (TTS)'**
  String get ttsModelLabel;

  /// No description provided for @ttsViModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese TTS (Piper)'**
  String get ttsViModelLabel;

  /// No description provided for @micPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Microphone Access'**
  String get micPermissionTitle;

  /// No description provided for @micPermissionMessage.
  ///
  /// In en, this message translates to:
  /// **'The app needs microphone access to hear you speak English.'**
  String get micPermissionMessage;

  /// No description provided for @micPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission denied. Go to Settings → App Permissions → Microphone.'**
  String get micPermissionDenied;

  /// No description provided for @micPermissionGrant.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get micPermissionGrant;

  /// No description provided for @recordingListening.
  ///
  /// In en, this message translates to:
  /// **'Listening...'**
  String get recordingListening;

  /// No description provided for @recordingProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing speech...'**
  String get recordingProcessing;

  /// No description provided for @recordingEmpty.
  ///
  /// In en, this message translates to:
  /// **'No speech detected. Please try again.'**
  String get recordingEmpty;

  /// No description provided for @sttModelLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading speech recognition...'**
  String get sttModelLoading;

  /// No description provided for @sttModelReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to listen'**
  String get sttModelReady;

  /// No description provided for @sttError.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition failed. Try again.'**
  String get sttError;

  /// No description provided for @textInputFallback.
  ///
  /// In en, this message translates to:
  /// **'Type instead'**
  String get textInputFallback;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'English Conversation'**
  String get chatTitle;

  /// No description provided for @chatWelcome.
  ///
  /// In en, this message translates to:
  /// **'Hi! Say or type something in English.'**
  String get chatWelcome;

  /// No description provided for @typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get typeMessage;

  /// No description provided for @tapAndHoldToRecord.
  ///
  /// In en, this message translates to:
  /// **'Tap to record'**
  String get tapAndHoldToRecord;

  /// No description provided for @stopRecording.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get stopRecording;

  /// No description provided for @recordingInProgress.
  ///
  /// In en, this message translates to:
  /// **'Recording… tap mic to stop'**
  String get recordingInProgress;

  /// No description provided for @aiThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking...'**
  String get aiThinking;

  /// No description provided for @aiSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Speaking...'**
  String get aiSpeaking;

  /// No description provided for @modelsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading AI models...'**
  String get modelsLoading;

  /// No description provided for @slmWarmingUp.
  ///
  /// In en, this message translates to:
  /// **'Preparing AI — first load takes 1-2 min…'**
  String get slmWarmingUp;

  /// No description provided for @playAudio.
  ///
  /// In en, this message translates to:
  /// **'Play audio'**
  String get playAudio;

  /// No description provided for @injectionBlocked.
  ///
  /// In en, this message translates to:
  /// **'Please ask an English learning question!'**
  String get injectionBlocked;

  /// No description provided for @contentFiltered.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate content was filtered.'**
  String get contentFiltered;

  /// No description provided for @conversationReset.
  ///
  /// In en, this message translates to:
  /// **'Conversation history cleared.'**
  String get conversationReset;

  /// No description provided for @startConversation.
  ///
  /// In en, this message translates to:
  /// **'Start Conversation'**
  String get startConversation;

  /// No description provided for @freeChatMode.
  ///
  /// In en, this message translates to:
  /// **'Free Chat'**
  String get freeChatMode;

  /// No description provided for @grammarMode.
  ///
  /// In en, this message translates to:
  /// **'Grammar Correction'**
  String get grammarMode;

  /// No description provided for @vocabMode.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary'**
  String get vocabMode;

  /// No description provided for @resetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetTitle;

  /// No description provided for @resetConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Clear conversation history?'**
  String get resetConfirmMessage;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @filteredFallback.
  ///
  /// In en, this message translates to:
  /// **'I can help you practice English! What would you like to learn?'**
  String get filteredFallback;

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFound;

  /// No description provided for @noConnectionError.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please check your Wi-Fi and try again.'**
  String get noConnectionError;

  /// No description provided for @missionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Learning Path'**
  String get missionsTitle;

  /// No description provided for @missionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No missions available yet. Check back soon!'**
  String get missionsEmpty;

  /// No description provided for @missionStart.
  ///
  /// In en, this message translates to:
  /// **'Start Mission'**
  String get missionStart;

  /// No description provided for @missionEstimatedTime.
  ///
  /// In en, this message translates to:
  /// **'Estimated time'**
  String get missionEstimatedTime;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minutes;

  /// No description provided for @missionNewWords.
  ///
  /// In en, this message translates to:
  /// **'new words'**
  String get missionNewWords;

  /// No description provided for @missionComplete.
  ///
  /// In en, this message translates to:
  /// **'Mission Complete!'**
  String get missionComplete;

  /// No description provided for @missionCoins.
  ///
  /// In en, this message translates to:
  /// **'coins'**
  String get missionCoins;

  /// No description provided for @missionTime.
  ///
  /// In en, this message translates to:
  /// **'time'**
  String get missionTime;

  /// No description provided for @missionScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get missionScore;

  /// No description provided for @missionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get missionContinue;

  /// No description provided for @missionNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get missionNext;

  /// No description provided for @missionCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get missionCheck;

  /// No description provided for @missionCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get missionCorrect;

  /// No description provided for @missionIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Not quite — try again next time!'**
  String get missionIncorrect;

  /// No description provided for @missionVocabWarmup.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary'**
  String get missionVocabWarmup;

  /// No description provided for @missionTapToFlip.
  ///
  /// In en, this message translates to:
  /// **'Tap to see meaning'**
  String get missionTapToFlip;

  /// No description provided for @missionQuiz.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get missionQuiz;

  /// No description provided for @missionWritePractice.
  ///
  /// In en, this message translates to:
  /// **'Writing Practice'**
  String get missionWritePractice;

  /// No description provided for @missionRoleplay.
  ///
  /// In en, this message translates to:
  /// **'Roleplay'**
  String get missionRoleplay;

  /// No description provided for @missionYourRole.
  ///
  /// In en, this message translates to:
  /// **'Your role'**
  String get missionYourRole;

  /// No description provided for @missionAiRole.
  ///
  /// In en, this message translates to:
  /// **'AI role'**
  String get missionAiRole;

  /// No description provided for @missionTurns.
  ///
  /// In en, this message translates to:
  /// **'Turns'**
  String get missionTurns;

  /// No description provided for @missionRoleplayComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Voice roleplay will be available in the next update. Tap Continue to finish.'**
  String get missionRoleplayComingSoon;

  /// No description provided for @farmTitle.
  ///
  /// In en, this message translates to:
  /// **'English Farm'**
  String get farmTitle;

  /// No description provided for @farmCoins.
  ///
  /// In en, this message translates to:
  /// **'Coins'**
  String get farmCoins;

  /// No description provided for @farmStreak.
  ///
  /// In en, this message translates to:
  /// **'day streak'**
  String get farmStreak;

  /// No description provided for @farmLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String farmLevel(int level);

  /// No description provided for @farmWords.
  ///
  /// In en, this message translates to:
  /// **'Words learned'**
  String get farmWords;

  /// No description provided for @farmMissions.
  ///
  /// In en, this message translates to:
  /// **'Missions done'**
  String get farmMissions;

  /// No description provided for @farmMorningHarvest.
  ///
  /// In en, this message translates to:
  /// **'Morning Harvest'**
  String get farmMorningHarvest;

  /// No description provided for @farmReviewWords.
  ///
  /// In en, this message translates to:
  /// **'Review {count} words'**
  String farmReviewWords(int count);

  /// No description provided for @farmNoReview.
  ///
  /// In en, this message translates to:
  /// **'No words to review today!'**
  String get farmNoReview;

  /// No description provided for @farmStartLearning.
  ///
  /// In en, this message translates to:
  /// **'Start Learning'**
  String get farmStartLearning;

  /// No description provided for @farmFreeChat.
  ///
  /// In en, this message translates to:
  /// **'Free Chat'**
  String get farmFreeChat;

  /// No description provided for @navFarm.
  ///
  /// In en, this message translates to:
  /// **'Farm'**
  String get navFarm;

  /// No description provided for @navMissions.
  ///
  /// In en, this message translates to:
  /// **'Missions'**
  String get navMissions;

  /// No description provided for @navChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get navChat;

  /// No description provided for @navScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get navScan;

  /// No description provided for @navProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get navProgress;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Morning Harvest'**
  String get reviewTitle;

  /// No description provided for @reviewWordsToday.
  ///
  /// In en, this message translates to:
  /// **'{count} words to review'**
  String reviewWordsToday(int count);

  /// No description provided for @reviewTapToReveal.
  ///
  /// In en, this message translates to:
  /// **'Tap to reveal'**
  String get reviewTapToReveal;

  /// No description provided for @reviewForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot'**
  String get reviewForgot;

  /// No description provided for @reviewHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get reviewHard;

  /// No description provided for @reviewEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get reviewEasy;

  /// No description provided for @reviewComplete.
  ///
  /// In en, this message translates to:
  /// **'Harvest Complete!'**
  String get reviewComplete;

  /// No description provided for @reviewWordsReviewed.
  ///
  /// In en, this message translates to:
  /// **'Words reviewed'**
  String get reviewWordsReviewed;

  /// No description provided for @reviewAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get reviewAccuracy;

  /// No description provided for @reviewCoinsEarned.
  ///
  /// In en, this message translates to:
  /// **'Coins earned'**
  String get reviewCoinsEarned;

  /// No description provided for @reviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'No words to review today!'**
  String get reviewEmpty;

  /// No description provided for @vocabularyTitle.
  ///
  /// In en, this message translates to:
  /// **'My Words'**
  String get vocabularyTitle;

  /// No description provided for @vocabularyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No words yet. Complete a mission to start learning!'**
  String get vocabularyEmpty;

  /// No description provided for @scanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan to Learn'**
  String get scanTitle;

  /// No description provided for @scanInstructions.
  ///
  /// In en, this message translates to:
  /// **'Point your camera at English text'**
  String get scanInstructions;

  /// No description provided for @scanCapture.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get scanCapture;

  /// No description provided for @scanProcessing.
  ///
  /// In en, this message translates to:
  /// **'Reading text...'**
  String get scanProcessing;

  /// No description provided for @scanNoText.
  ///
  /// In en, this message translates to:
  /// **'No text found. Try again.'**
  String get scanNoText;

  /// No description provided for @scanResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Words Found'**
  String get scanResultTitle;

  /// No description provided for @scanLearnWords.
  ///
  /// In en, this message translates to:
  /// **'Learn These Words'**
  String get scanLearnWords;

  /// No description provided for @scanStartConversation.
  ///
  /// In en, this message translates to:
  /// **'Practice with AI'**
  String get scanStartConversation;

  /// No description provided for @unitGreetings.
  ///
  /// In en, this message translates to:
  /// **'Greetings & Introductions'**
  String get unitGreetings;

  /// No description provided for @unitShopping.
  ///
  /// In en, this message translates to:
  /// **'Numbers & Shopping'**
  String get unitShopping;

  /// No description provided for @unitFamily.
  ///
  /// In en, this message translates to:
  /// **'Family & Home'**
  String get unitFamily;

  /// No description provided for @unitFood.
  ///
  /// In en, this message translates to:
  /// **'Food & Restaurant'**
  String get unitFood;

  /// No description provided for @unitDirections.
  ///
  /// In en, this message translates to:
  /// **'Directions & Places'**
  String get unitDirections;

  /// No description provided for @missionHelloVisitor.
  ///
  /// In en, this message translates to:
  /// **'Hello, Visitor!'**
  String get missionHelloVisitor;

  /// No description provided for @missionAboutMe.
  ///
  /// In en, this message translates to:
  /// **'All About Me'**
  String get missionAboutMe;

  /// No description provided for @missionBuyVegetables.
  ///
  /// In en, this message translates to:
  /// **'Buying Vegetables'**
  String get missionBuyVegetables;

  /// No description provided for @missionMoneyExchange.
  ///
  /// In en, this message translates to:
  /// **'Money Exchange'**
  String get missionMoneyExchange;

  /// No description provided for @missionIntroduceFamily.
  ///
  /// In en, this message translates to:
  /// **'My Family'**
  String get missionIntroduceFamily;

  /// No description provided for @missionDescribeHome.
  ///
  /// In en, this message translates to:
  /// **'Our Home'**
  String get missionDescribeHome;

  /// No description provided for @missionOrderFood.
  ///
  /// In en, this message translates to:
  /// **'Order Vietnamese Food'**
  String get missionOrderFood;

  /// No description provided for @missionExplainFood.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese Food Explained'**
  String get missionExplainFood;

  /// No description provided for @missionGiveDirections.
  ///
  /// In en, this message translates to:
  /// **'Give Directions'**
  String get missionGiveDirections;

  /// No description provided for @missionTouristSpots.
  ///
  /// In en, this message translates to:
  /// **'Tourist Spots'**
  String get missionTouristSpots;

  /// No description provided for @memorySettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Learning Memory'**
  String get memorySettingsTitle;

  /// No description provided for @memoryProfileSection.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get memoryProfileSection;

  /// No description provided for @memoryDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display Name (optional)'**
  String get memoryDisplayName;

  /// No description provided for @memoryDisplayNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name (seen only by you)'**
  String get memoryDisplayNameHint;

  /// No description provided for @memoryPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Your name is stored on this device only and helps the AI personalize lessons.'**
  String get memoryPrivacyNote;

  /// No description provided for @memoryClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All Memory'**
  String get memoryClearAll;

  /// No description provided for @memoryClearConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear Memory?'**
  String get memoryClearConfirmTitle;

  /// No description provided for @memoryClearConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will delete your learning profile, error history, and session records. This cannot be undone.'**
  String get memoryClearConfirmMessage;

  /// No description provided for @memoryClearConfirmYes.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get memoryClearConfirmYes;

  /// No description provided for @memoryClearSuccess.
  ///
  /// In en, this message translates to:
  /// **'Memory cleared.'**
  String get memoryClearSuccess;

  /// No description provided for @memoryErrorHistory.
  ///
  /// In en, this message translates to:
  /// **'Error History'**
  String get memoryErrorHistory;

  /// No description provided for @memoryErrorEmpty.
  ///
  /// In en, this message translates to:
  /// **'No errors recorded yet.'**
  String get memoryErrorEmpty;

  /// No description provided for @memoryRecentSessions.
  ///
  /// In en, this message translates to:
  /// **'Recent Sessions'**
  String get memoryRecentSessions;

  /// No description provided for @memorySessionEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sessions recorded yet.'**
  String get memorySessionEmpty;

  /// No description provided for @memorySessionFreeChat.
  ///
  /// In en, this message translates to:
  /// **'Free Chat'**
  String get memorySessionFreeChat;

  /// No description provided for @memorySessionMission.
  ///
  /// In en, this message translates to:
  /// **'Mission'**
  String get memorySessionMission;

  /// No description provided for @memorySessionScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get memorySessionScan;

  /// No description provided for @memorySessionTurns.
  ///
  /// In en, this message translates to:
  /// **'{count} turns'**
  String memorySessionTurns(int count);

  /// No description provided for @memorySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get memorySaved;

  /// No description provided for @chatHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat History'**
  String get chatHistoryTitle;

  /// No description provided for @chatNewSession.
  ///
  /// In en, this message translates to:
  /// **'New Chat'**
  String get chatNewSession;

  /// No description provided for @chatHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No previous chats'**
  String get chatHistoryEmpty;

  /// No description provided for @chatHistoryToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get chatHistoryToday;

  /// No description provided for @chatHistoryYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get chatHistoryYesterday;

  /// No description provided for @chatHistoryEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get chatHistoryEarlier;

  /// No description provided for @chatSessionRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get chatSessionRename;

  /// No description provided for @chatSessionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get chatSessionDelete;

  /// No description provided for @chatSessionRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename chat'**
  String get chatSessionRenameTitle;

  /// No description provided for @chatSessionRenameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter chat name'**
  String get chatSessionRenameHint;

  /// No description provided for @chatSessionDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete chat?'**
  String get chatSessionDeleteTitle;

  /// No description provided for @chatSessionDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This chat and all its messages will be permanently deleted.'**
  String get chatSessionDeleteMessage;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @noSpeechDetected.
  ///
  /// In en, this message translates to:
  /// **'No speech detected. Try again!'**
  String get noSpeechDetected;

  /// No description provided for @aiHeard.
  ///
  /// In en, this message translates to:
  /// **'AI heard:'**
  String get aiHeard;

  /// No description provided for @pronunciationHint.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation tip'**
  String get pronunciationHint;

  /// No description provided for @analyzingPhoto.
  ///
  /// In en, this message translates to:
  /// **'Analyzing photo...'**
  String get analyzingPhoto;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @preTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Get Ready'**
  String get preTaskTitle;

  /// No description provided for @preTaskStartButton.
  ///
  /// In en, this message translates to:
  /// **'Start Learning'**
  String get preTaskStartButton;

  /// No description provided for @preTaskTodayGoal.
  ///
  /// In en, this message translates to:
  /// **'Today\'s scenario'**
  String get preTaskTodayGoal;

  /// No description provided for @preTaskGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'You will learn'**
  String get preTaskGoalLabel;

  /// No description provided for @preTaskKeyStructure.
  ///
  /// In en, this message translates to:
  /// **'Key structure'**
  String get preTaskKeyStructure;

  /// No description provided for @languageFocusTitle.
  ///
  /// In en, this message translates to:
  /// **'Grammar Focus'**
  String get languageFocusTitle;

  /// No description provided for @languageFocusContinue.
  ///
  /// In en, this message translates to:
  /// **'Got it, let\'s write'**
  String get languageFocusContinue;

  /// No description provided for @languageFocusCommonMistake.
  ///
  /// In en, this message translates to:
  /// **'Common mistake'**
  String get languageFocusCommonMistake;

  /// No description provided for @languageFocusSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See correct form'**
  String get languageFocusSeeAll;

  /// No description provided for @listenAndRead.
  ///
  /// In en, this message translates to:
  /// **'Listen & Read'**
  String get listenAndRead;

  /// No description provided for @listenPlay.
  ///
  /// In en, this message translates to:
  /// **'Play audio'**
  String get listenPlay;

  /// No description provided for @listenReady.
  ///
  /// In en, this message translates to:
  /// **'Got it, answer questions'**
  String get listenReady;

  /// No description provided for @missionExitTitle.
  ///
  /// In en, this message translates to:
  /// **'Quit mission?'**
  String get missionExitTitle;

  /// No description provided for @missionExitMessage.
  ///
  /// In en, this message translates to:
  /// **'Your progress in this activity will not be saved.'**
  String get missionExitMessage;

  /// No description provided for @missionExitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get missionExitConfirm;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
