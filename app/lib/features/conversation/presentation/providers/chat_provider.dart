import 'dart:async';
import 'dart:io';
import 'dart:ui' show AppLifecycleState;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart'
    show AppLifecycleListener, FlutterError, WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/database/app_database.dart';
import 'package:seedsower_ai/database/daos/chat_messages_dao.dart';
import 'package:seedsower_ai/database/daos/session_summary_dao.dart';
import 'package:seedsower_ai/database/tables/chat_messages_table.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/conversation_turn_event.dart';
import 'package:seedsower_ai/features/ai_pipeline/presentation/providers/pipeline_providers.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_message.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_state.dart';
import 'package:seedsower_ai/features/memory/data/memory_repository.dart';
import 'package:seedsower_ai/features/memory/data/services/session_summarizer.dart';
import 'package:seedsower_ai/features/memory/domain/models/student_memory.dart';
import 'package:seedsower_ai/features/memory/presentation/providers/memory_providers.dart';
import 'package:seedsower_ai/features/vision/presentation/providers/vision_providers.dart';

/// Factory for creating [AudioPlayer] instances (injectable for tests).
typedef AudioPlayerFactory = AudioPlayer Function();

/// Default factory that creates a real [AudioPlayer].
AudioPlayer _defaultAudioPlayerFactory() => AudioPlayer();

/// Provider to allow overriding the audio player factory in tests.
final audioPlayerFactoryProvider = Provider<AudioPlayerFactory>((ref) {
  return _defaultAudioPlayerFactory;
});

/// Manages the chat conversation state.
///
/// Delegates AI processing to [ConversationPipeline] and translates
/// [ConversationTurnEvent]s into [ChatViewState] updates.
///
/// Messages are persisted to [ChatMessagesTable] linked to the current
/// session so they can be loaded back from the chat history drawer.
class ChatNotifier extends Notifier<ChatViewState> {
  StreamSubscription<ConversationTurnEvent>? _subscription;
  AudioPlayer? _player;
  int _messageCounter = 0;
  int _turnCount = 0;

  /// Eagerly captured in [build] so they're available inside [ref.onDispose]
  /// (where [ref.read] is forbidden).
  late MemoryRepository _memoryRepo;
  late DeterministicSummarizer _summarizer;
  late ChatMessagesDao _messagesDao;
  late SessionSummaryDao _sessionSummaryDao;

  /// True once we've saved the auto-generated title for the current session.
  bool _titleSaved = false;

  /// Maps turnId → AiMessage.id so [TurnAudioReady] can find the right message.
  final Map<int, String> _turnIdToMsgId = {};

  /// Maps AiMessage.id → DB row ID so the audio path can be persisted.
  final Map<String, int> _msgIdToRowId = {};

  /// Handle for the active memory session. Null until the first student
  /// interaction (lazy start so opening the Chat tab alone doesn't create a
  /// session row).
  SessionHandle? _sessionHandle;

  /// Accumulates student utterances for keyword extraction on session end.
  final List<String> _studentUtterances = [];

  /// Detects app resume from background so we can re-check session state.
  AppLifecycleListener? _lifecycleListener;

  /// Counter for generating unique audio file names across sessions.
  int _audioFileCounter = 0;

  @override
  ChatViewState build() {
    final pipeline = ref.watch(conversationPipelineProvider);
    final createPlayer = ref.watch(audioPlayerFactoryProvider);
    _player = createPlayer();
    _memoryRepo = ref.read(memoryRepositoryProvider);
    _summarizer = ref.read(sessionSummarizerProvider);
    _messagesDao = ref.read(chatMessagesDaoProvider);
    _sessionSummaryDao = ref.read(sessionSummaryDaoProvider);

    _subscription = pipeline.turnEvents.listen(_handleEvent);

    // Listen for app resume from background — on aggressive OEMs like MIUI
    // the Activity may be recreated while the process stays alive, losing
    // provider state. Re-check session state when the app comes back.
    // Guard: WidgetsBinding may not be initialised in pure unit tests.
    try {
      WidgetsBinding.instance; // throws if not initialised
      _lifecycleListener = AppLifecycleListener(
        onStateChange: _onAppLifecycleChanged,
      );
    } on FlutterError catch (_) {
      // No binding — running in a pure Dart test, skip lifecycle listener.
    }

    ref.onDispose(() {
      _subscription?.cancel();
      _player?.dispose();
      _lifecycleListener?.dispose();
      _lifecycleListener = null;
      _endSession();
    });

    return const ChatViewState();
  }

  /// Send a text message (skip STT).
  Future<void> sendText(String text) async {
    if (text.trim().isEmpty) return;

    // Auto-recover from error state — user typing is a natural retry signal.
    if (state.phase is ChatError) {
      state = state.copyWith(phase: const ChatReady());
    }

    final trimmed = text.trim();

    // Lazy-start session on first interaction.
    await _ensureSession();

    _studentUtterances.add(trimmed);
    _turnCount++;

    // Auto-title the session from the first student message.
    if (!_titleSaved) {
      _titleSaved = true; // set synchronously to prevent race
      unawaited(_autoTitleSession(trimmed));
    }

    // Add student message immediately.
    final msg = StudentMessage(
      id: _nextId(),
      text: trimmed,
      timestamp: DateTime.now(),
    );
    _addMessage(msg);
    unawaited(_persistMessage(msg));

    final pipeline = ref.read(conversationPipelineProvider);
    await pipeline.sendText(trimmed);
  }

  /// Start voice recording.
  Future<void> startRecording() async {
    // Lazy-start session on first interaction.
    await _ensureSession();

    final pipeline = ref.read(conversationPipelineProvider);
    await pipeline.startRecording();
  }

  /// Stop recording and process through the pipeline.
  Future<void> stopRecording() async {
    final pipeline = ref.read(conversationPipelineProvider);
    await pipeline.stopAndProcess();
  }

  /// Pre-creates the session if not already open.
  ///
  /// Must be called before [sendImage] launches the system camera/gallery
  /// picker. When the picker backgrounds the Flutter app and it resumes,
  /// [_autoRestoreLastSession] fires and would load the previous session
  /// (because [_sessionHandle] is null on a fresh chat). Claiming the session
  /// first prevents the hijack.
  Future<void> claimSession() => _ensureSession();

  /// Send a photo for vision-based vocabulary learning.
  ///
  /// Flow: capture image → VisionService describes objects → SLM teaches
  /// vocabulary about those objects → TTS speaks the response. The vision
  /// step is cloud-only (Gemini); the rest goes through the existing pipeline.
  Future<void> sendImage(File image) async {
    if (state.phase is ChatProcessingVision ||
        state.phase is ChatThinking ||
        state.phase is ChatTranscribing) return;

    await _ensureSession();

    // Add student message with image immediately.
    final msg = StudentMessage(
      id: _nextId(),
      text: '',
      timestamp: DateTime.now(),
      imagePath: image.path,
    );
    _addMessage(msg);
    unawaited(_persistMessage(msg));

    state = state.copyWith(phase: const ChatProcessingVision());

    try {
      final vision = ref.read(visionServiceProvider);
      final description = await vision.describeImage(image);

      if (description.isEmpty) {
        state = state.copyWith(phase: const ChatReady());
        return;
      }

      // Use the normal conversationRoleplay system prompt (already set) so the
      // model's 2-4 sentence rule keeps the response within cloudMaxTokens (150).
      // Asking for 1-2 words prevents the model from listing all objects and
      // overflowing the token budget (3+ items ≈ 200+ tokens).
      state = state.copyWith(phase: const ChatThinking());

      // sendText would add another StudentMessage — call pipeline directly.
      _studentUtterances.add('[image: $description]');
      _turnCount++;
      if (!_titleSaved) {
        _titleSaved = true;
        unawaited(_autoTitleSession(description));
      }

      final pipeline = ref.read(conversationPipelineProvider);
      await pipeline.sendText(
        'Tôi vừa chụp ảnh, trong ảnh có: $description. '
        'Hãy chọn 1-2 từ tiếng Anh thú vị nhất và dạy tôi nghĩa + câu ví dụ ngắn nhé!',
      );
    } on NoConnection {
      print('[Vision] sendImage: no internet');
      state = state.copyWith(
        phase: ChatError(
          failure: const VisionFailed(
            error: 'Photo analysis requires internet connection',
          ),
          phase: 'vision',
        ),
      );
    } on AllProvidersExhausted {
      print('[Vision] sendImage: all providers exhausted');
      state = state.copyWith(
        phase: ChatError(
          failure: const VisionFailed(error: 'All vision providers failed'),
          phase: 'vision',
        ),
      );
    } catch (e) {
      print('[Vision] sendImage unexpected error: $e');
      state = state.copyWith(
        phase: ChatError(
          failure: VisionFailed(error: e.toString()),
          phase: 'vision',
        ),
      );
    }
  }

  /// Play an AI audio response.
  Future<void> playAudio(String path) async {
    state = state.copyWith(phase: const ChatSpeaking());
    try {
      await _player?.stop();
      await _player?.setFilePath(path);
      // Seek to start forces the audio buffer to be fully loaded before
      // play() begins output. Without this, the first playback on Android
      // clips the first 1-2 words because AudioTrack initialisation
      // (~300ms) races with the start of audio decoding.
      await _player?.seek(Duration.zero);
      await _player?.play();
    } finally {
      state = state.copyWith(phase: const ChatReady());
    }
  }

  /// Cancel the current operation.
  void cancel() {
    final pipeline = ref.read(conversationPipelineProvider);
    pipeline.cancel();
    state = state.copyWith(phase: const ChatReady(), clearPartial: true);
  }

  /// Transition from [ChatSilenceDetected] back to [ChatReady] after the
  /// UI has shown the "no speech" notification.
  void clearSilenceDetected() {
    if (state.phase is ChatSilenceDetected) {
      state = state.copyWith(phase: const ChatReady());
    }
  }

  /// Starts a fresh conversation, ending the current session gracefully.
  void newChat() {
    _endSession();

    unawaited(_player?.stop()); // stop any active playback before resetting
    final pipeline = ref.read(conversationPipelineProvider);
    pipeline.resetConversation();
    _messageCounter = 0;
    _turnCount = 0;
    _titleSaved = false;
    _turnIdToMsgId.clear();
    _msgIdToRowId.clear();
    _studentUtterances.clear();
    state = const ChatViewState();
  }

  /// Loads messages from a previous session into the UI so the student can
  /// continue the conversation. The SLM context is seeded from the loaded
  /// messages via [ConversationPipeline.seedHistory] so the model has full
  /// context for subsequent replies.
  ///
  /// AI messages that are missing audio (e.g. because the app was killed
  /// during TTS synthesis) are re-synthesized in the background.
  ///
  /// New messages typed after loading continue in the **same** session row
  /// so the chat history stays coherent.
  Future<void> loadSession(int sessionId) async {
    // End whatever is currently open.
    _endSession();

    unawaited(_player?.stop()); // stop any active playback before resetting
    final pipeline = ref.read(conversationPipelineProvider);
    pipeline.resetConversation();
    _messageCounter = 0;
    _turnCount = 0;
    _titleSaved = false;
    _turnIdToMsgId.clear();
    _msgIdToRowId.clear();
    _studentUtterances.clear();

    try {
      final sessionRow = await _sessionSummaryDao.getById(sessionId);
      final rows = await _messagesDao.messagesForSession(sessionId);
      final messages = await Future.wait(
        rows.map<Future<ChatMessage>>(_rowToMessage),
      );

      // Resume the session so new messages are appended to this session
      // instead of creating a brand-new one. Use the row's real startedAt
      // so error counting in endSession covers the full session span.
      _sessionHandle = SessionHandle(
        id: sessionId,
        startedAt: sessionRow?.startedAt ?? DateTime.now(),
      );
      _titleSaved = true; // session already has a title — don't overwrite it
      _turnCount = messages.length;

      state = ChatViewState(
        messages: messages,
        activeSessionId: sessionId,
      );

      // Seed SLM history so the model has context from the loaded session.
      // Fire-and-forget — seeding must never block the UI.
      unawaited(_seedHistoryFromMessages(rows));

      // Re-synthesize audio for AI messages that lost their audio file
      // (e.g. app killed during TTS synthesis, or cache cleared by OS).
      unawaited(_resynthesizeMissingAudio(messages, rows));
    } catch (_) {
      // If load fails, just start fresh — never block the user.
      state = const ChatViewState();
    }
  }

  // ------------------------------------------------------------------
  // Event handling
  // ------------------------------------------------------------------

  void _handleEvent(ConversationTurnEvent event) {
    switch (event) {
      case TurnRecording():
        state = state.copyWith(phase: ChatRecording(startedAt: DateTime.now()));

      case TurnTranscribing():
        state = state.copyWith(phase: const ChatTranscribing());

      case TurnTranscribed(:final text):
        _studentUtterances.add(text);
        _turnCount++;
        // Auto-title the session from the first student utterance.
        if (!_titleSaved) {
          _titleSaved = true; // set synchronously to prevent race
          unawaited(_autoTitleSession(text));
        }
        final msg = StudentMessage(
          id: _nextId(),
          text: text,
          timestamp: DateTime.now(),
          transcription: text,
        );
        _addMessage(msg);
        unawaited(_persistMessage(msg));

      case TurnGenerating(:final tokensSoFar):
        state = state.copyWith(
          phase: const ChatThinking(),
          partialAiResponse: tokensSoFar,
        );

      case TurnGenerated(:final fullResponse, :final wasFiltered, :final turnId):
        final msg = AiMessage(
          id: _nextId(),
          text: fullResponse,
          timestamp: DateTime.now(),
          isFiltered: wasFiltered,
        );
        _turnIdToMsgId[turnId] = msg.id;
        _addMessage(msg);
        unawaited(_persistMessage(msg));
        state = state.copyWith(clearPartial: true);

      case TurnSynthesizing():
        state = state.copyWith(phase: const ChatSpeaking());

      case TurnAudioReady(:final audioPath, :final turnId, :final isPartial):
        // When isPartial, keep the turnId in the map — TurnAudioFull follows.
        final targetMsgId = isPartial
            ? _turnIdToMsgId[turnId]
            : _turnIdToMsgId.remove(turnId);
        if (targetMsgId == null) break; // stale event from a reset session

        final messages = List<ChatMessage>.of(state.messages);
        for (var i = 0; i < messages.length; i++) {
          if (messages[i].id == targetMsgId && messages[i] is AiMessage) {
            final msg = messages[i] as AiMessage;
            messages[i] = AiMessage(
              id: msg.id,
              text: msg.text,
              timestamp: msg.timestamp,
              audioPath: audioPath,
              isFiltered: msg.isFiltered,
            );
            break;
          }
        }
        state = state.copyWith(messages: messages);
        // Only persist when this is the final (non-partial) audio.
        if (!isPartial) {
          final aiRowId = _msgIdToRowId[targetMsgId];
          if (aiRowId != null) {
            unawaited(
              _messagesDao.updateAudioPath(aiRowId, audioPath).catchError((_) {}),
            );
          }
        }

      case TurnAudioFull(:final audioPath, :final turnId):
        // Full merged audio is ready — update the message path and persist.
        final targetMsgId = _turnIdToMsgId.remove(turnId);
        if (targetMsgId == null) break;

        final messages = List<ChatMessage>.of(state.messages);
        for (var i = 0; i < messages.length; i++) {
          if (messages[i].id == targetMsgId && messages[i] is AiMessage) {
            final msg = messages[i] as AiMessage;
            messages[i] = AiMessage(
              id: msg.id,
              text: msg.text,
              timestamp: msg.timestamp,
              audioPath: audioPath,
              isFiltered: msg.isFiltered,
            );
            break;
          }
        }
        state = state.copyWith(messages: messages);
        final aiRowId = _msgIdToRowId[targetMsgId];
        if (aiRowId != null) {
          unawaited(
            _messagesDao.updateAudioPath(aiRowId, audioPath).catchError((_) {}),
          );
        }

      case TurnComplete():
        state = state.copyWith(phase: const ChatReady());

      case TurnError(:final failure, :final phase):
        state = state.copyWith(
          phase: ChatError(failure: failure, phase: phase),
          clearPartial: true,
        );

      case TurnInjectionBlocked():
        _addMessage(SystemMessage(
          id: _nextId(),
          text: '',
          timestamp: DateTime.now(),
          kind: SystemMessageKind.injectionBlocked,
        ));
        state = state.copyWith(phase: const ChatReady());

      case TurnSilenceDetected():
        // Go back to ready — the UI (SnackBar) handles the notification.
        state = state.copyWith(phase: const ChatSilenceDetected());

      case TurnOutputFiltered():
        final msg = AiMessage(
          id: _nextId(),
          text: '',
          timestamp: DateTime.now(),
          isFiltered: true,
        );
        _addMessage(msg);
        unawaited(_persistMessage(msg));
        state = state.copyWith(phase: const ChatReady(), clearPartial: true);
    }
  }

  // ------------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------------

  void _addMessage(ChatMessage message) {
    state = state.copyWith(
      messages: [...state.messages, message],
    );
  }

  String _nextId() {
    _messageCounter++;
    return 'msg_$_messageCounter';
  }

  /// Persists [message] to the DB under the current session.
  ///
  /// Skips [SystemMessage] (ephemeral UI state, not worth storing).
  /// For [AiMessage], stores the row ID in [_msgIdToRowId] so that a
  /// subsequent [TurnAudioReady] event can persist the audio path.
  /// Fire-and-forget — never blocks the UI.
  Future<void> _persistMessage(ChatMessage message) async {
    final handle = _sessionHandle;
    if (handle == null) return;
    if (message is SystemMessage) return;

    final role = message is StudentMessage ? 'student' : 'ai';
    final isFiltered = message is AiMessage && message.isFiltered;
    final audioPath = message is AiMessage ? message.audioPath : null;
    final imagePath = message is StudentMessage ? message.imagePath : null;

    try {
      final rowId = await _messagesDao.insertMessage(
        ChatMessagesTableCompanion.insert(
          sessionId: handle.id,
          role: role,
          content: message.text,
          isFiltered: Value(isFiltered),
          createdAt: message.timestamp,
          audioPath: Value(audioPath),
          imagePath: Value(imagePath),
        ),
      );
      if (message is AiMessage) {
        _msgIdToRowId[message.id] = rowId;
      }
    } catch (_) {
      // Persistence must never block the conversation.
    }
  }

  /// Converts a [ChatMessageRow] back to a domain [ChatMessage].
  ///
  /// Uses async [File.exists] to avoid blocking the UI isolate.
  Future<ChatMessage> _rowToMessage(ChatMessageRow row) async {
    if (row.role == 'student') {
      // Only restore imagePath when the file still exists on disk.
      String? restoredImagePath;
      if (row.imagePath != null && await File(row.imagePath!).exists()) {
        restoredImagePath = row.imagePath;
      }
      return StudentMessage(
        id: 'hist_${row.id}',
        text: row.content,
        timestamp: row.createdAt,
        imagePath: restoredImagePath,
      );
    }
    // Only restore audioPath when the file still exists on disk (the OS may
    // have cleared the cache directory between app launches).
    String? restoredAudioPath;
    if (row.audioPath != null && await File(row.audioPath!).exists()) {
      restoredAudioPath = row.audioPath;
    }
    return AiMessage(
      id: 'hist_${row.id}',
      text: row.content,
      timestamp: row.createdAt,
      audioPath: restoredAudioPath,
      isFiltered: row.isFiltered,
    );
  }

  // ------------------------------------------------------------------
  // App lifecycle
  // ------------------------------------------------------------------

  /// Called when the app transitions between foreground/background states.
  ///
  /// On aggressive OEMs (MIUI, OneUI) the Activity may be destroyed while
  /// the process survives. When the user returns, the Riverpod notifier
  /// gets rebuilt with empty state. This handler restores the current
  /// session if the state was lost during the background period.
  void _onAppLifecycleChanged(AppLifecycleState lifecycleState) {
    if (lifecycleState == AppLifecycleState.resumed) {
      // If we already have messages or an active session, nothing to do.
      if (_sessionHandle != null || state.messages.isNotEmpty) return;
      // State was lost — try to restore the most recent session.
      Future.microtask(_autoRestoreLastSession);
    }
  }

  // ------------------------------------------------------------------
  // Session lifecycle
  // ------------------------------------------------------------------

  /// Restores the most recent session only after a background resume that
  /// lost provider state (aggressive OEMs). NOT called on cold start —
  /// the user gets a fresh chat on app launch.
  Future<void> _autoRestoreLastSession() async {
    if (_sessionHandle != null || state.messages.isNotEmpty) return;

    try {
      final sessions = await _sessionSummaryDao.recentSessions(limit: 1);
      if (_sessionHandle != null || state.messages.isNotEmpty) return;
      if (sessions.isNotEmpty) {
        await loadSession(sessions.first.id);
      }
    } catch (_) {
      // Restore is best-effort — never block the UI.
    }
  }

  /// Auto-generates a session title from the first [studentText] (<=40 chars).
  /// Fire-and-forget — never blocks the conversation.
  ///
  /// Callers must set [_titleSaved] = true synchronously before calling this
  /// via [unawaited] to prevent race conditions.
  Future<void> _autoTitleSession(String studentText) async {
    final handle = _sessionHandle;
    if (handle == null) return;
    final raw = studentText.trim();
    final title = raw.length > 40 ? '${raw.substring(0, 40)}...' : raw;
    try {
      await _sessionSummaryDao.updateTitle(handle.id, title);
    } catch (_) {
      // Title is cosmetic — never block the conversation.
    }
  }

  /// Lazily starts a memory session row on first student interaction.
  Future<void> _ensureSession() async {
    if (_sessionHandle != null) return;
    try {
      _sessionHandle = await _memoryRepo.startSession(
        mode: SessionMode.freeChat,
      );
      // Update activeSessionId so the drawer highlights the current session.
      state = state.copyWith(activeSessionId: _sessionHandle!.id);
    } catch (_) {
      // Memory must never block the conversation.
    }
  }

  /// Ends the current session (if any), extracting topic keywords from
  /// accumulated student utterances. Fire-and-forget.
  void _endSession() {
    final handle = _sessionHandle;
    if (handle == null) return;
    _sessionHandle = null;

    final keywords = _summarizer.extractKeywords(_studentUtterances);
    final turns = _turnCount;

    // Intentionally not awaited — session write must never block dispose.
    unawaited(_endSessionSafe(handle, keywords, turns));
  }

  Future<void> _endSessionSafe(
    SessionHandle handle,
    List<String> keywords,
    int turns,
  ) async {
    try {
      await _memoryRepo.endSession(
        handle,
        topicKeywords: keywords,
        turnCount: turns,
      );
    } catch (_) {
      // Memory must never block the conversation.
    }
  }

  // ------------------------------------------------------------------
  // Session restoration helpers
  // ------------------------------------------------------------------

  /// Seeds SLM history from loaded DB rows so the model has context from
  /// the previous session. Best-effort — failures silently ignored.
  Future<void> _seedHistoryFromMessages(List<ChatMessageRow> rows) async {
    try {
      final pipeline = ref.read(conversationPipelineProvider);
      final historyPairs = rows
          .map((r) => (r.role, r.content))
          .toList();
      await pipeline.seedHistory(historyPairs);
    } catch (_) {
      // Seeding must never block the UI.
    }
  }

  /// Re-synthesizes TTS audio for AI messages that are missing their audio
  /// files (e.g. app was killed during synthesis, or OS cleared cache).
  ///
  /// Runs sequentially to avoid overloading the TTS engine. Updates both
  /// the in-memory state and the DB as each file completes.
  Future<void> _resynthesizeMissingAudio(
    List<ChatMessage> messages,
    List<ChatMessageRow> rows,
  ) async {
    final pipeline = ref.read(conversationPipelineProvider);

    // Resolve audio cache directory.
    String audioCacheDir;
    try {
      final cacheDir = await getApplicationCacheDirectory();
      audioCacheDir = '${cacheDir.path}/tts_audio';
      await Directory(audioCacheDir).create(recursive: true);
    } catch (_) {
      return; // Can't resolve cache dir — skip resynthesis.
    }

    for (var i = 0; i < messages.length; i++) {
      final msg = messages[i];
      if (msg is! AiMessage) continue;
      if (msg.audioPath != null) continue; // audio already exists
      if (msg.text.isEmpty) continue; // nothing to synthesize
      if (msg.isFiltered) continue; // filtered messages have no audio

      _audioFileCounter++;
      final audioPath =
          '$audioCacheDir/resync_${rows[i].id}_$_audioFileCounter.wav';

      try {
        await pipeline.resynthesizeAudio(msg.text, audioPath);

        // Update in-memory state.
        final currentMessages = List<ChatMessage>.of(state.messages);
        final idx = currentMessages.indexWhere((m) => m.id == msg.id);
        if (idx >= 0) {
          currentMessages[idx] = AiMessage(
            id: msg.id,
            text: msg.text,
            timestamp: msg.timestamp,
            audioPath: audioPath,
            isFiltered: msg.isFiltered,
          );
          state = state.copyWith(messages: currentMessages);
        }

        // Persist to DB.
        unawaited(
          _messagesDao
              .updateAudioPath(rows[i].id, audioPath)
              .catchError((_) {}),
        );
      } catch (_) {
        // Resynthesis must never block the conversation.
      }
    }
  }
}

final chatProvider =
    NotifierProvider<ChatNotifier, ChatViewState>(ChatNotifier.new);
