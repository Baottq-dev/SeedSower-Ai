import 'dart:async';
import 'dart:developer' as dev;
import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/core/safety/content_filter.dart';
import 'package:seedsower_ai/core/safety/prompt_guard.dart';
import 'package:seedsower_ai/core/utils/text_segmenter.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/prompt_templates.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/services/model_manager.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/pipeline_phase.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/conversation_turn_event.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/slm_repository.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/stt_repository.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/tts_repository.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_message.dart';
import 'package:seedsower_ai/features/memory/data/memory_repository.dart';
import 'package:seedsower_ai/features/memory/data/services/memory_injector.dart';

/// Orchestrates a full conversation turn: STT → SLM → TTS.
///
/// Emits [ConversationTurnEvent]s so the UI can show phase-specific
/// indicators (recording, transcribing, thinking, speaking).
///
/// Integrates [ContentFilter] and [PromptGuard] for child safety.
class ConversationPipeline {
  ConversationPipeline({
    required ModelManager modelManager,
    required SttRepository sttRepository,
    required SlmRepository slmRepository,
    required TtsRepository ttsRepository,
    required ContentFilter contentFilter,
    required PromptGuard promptGuard,
    MemoryRepository? memoryRepository,
    MemoryInjector? memoryInjector,
    String systemPrompt = PromptTemplates.conversationRoleplay,
  })  : _modelManager = modelManager,
        _stt = sttRepository,
        _slm = slmRepository,
        _tts = ttsRepository,
        _contentFilter = contentFilter,
        _promptGuard = promptGuard,
        _memoryRepository = memoryRepository,
        _memoryInjector = memoryInjector,
        _systemPrompt = systemPrompt;

  final ModelManager _modelManager;
  final SttRepository _stt;
  final SlmRepository _slm;
  final TtsRepository _tts;
  final ContentFilter _contentFilter;
  final PromptGuard _promptGuard;

  /// Optional long-term memory repository. When both this and
  /// [_memoryInjector] are non-null, each turn queries the memory snapshot
  /// and injects a `[STUDENT MEMORY]` block into the SLM system prompt.
  final MemoryRepository? _memoryRepository;
  final MemoryInjector? _memoryInjector;

  /// Cached path to the persistent TTS audio directory.
  /// Resolved lazily on first synthesis to avoid any async-at-init issues.
  String? _audioCacheDir;

  String _systemPrompt;
  bool _busy = false;
  bool _isRecording = false;
  bool _cancelled = false;
  int _turnCounter = 0;
  final _ttsAudioPaths = <String>[];

  /// Monotonically increasing counter. Incremented on every [resetConversation]
  /// call. Background TTS captures this value before its first `await` and
  /// aborts silently if the value has changed by the time synthesis completes,
  /// preventing stale [TurnAudioReady] events from leaking into a new session.
  int _sessionGeneration = 0;

  /// Monotonically increasing turn identifier. Incremented at the start of
  /// every [_processText] call. Passed through [TurnGenerated] and
  /// [TurnAudioReady] so the UI can match audio to the correct [AiMessage]
  /// even when multiple turns overlap.
  int _currentTurnId = 0;

  final _eventController =
      StreamController<ConversationTurnEvent>.broadcast();

  /// Broadcast stream of turn events.
  Stream<ConversationTurnEvent> get turnEvents => _eventController.stream;

  /// Whether a turn is currently in progress.
  bool get isBusy => _busy;

  // ------------------------------------------------------------------
  // Recording
  // ------------------------------------------------------------------

  /// Start recording from the microphone.
  ///
  /// No AI model is loaded during recording — only the mic is active.
  /// Call [stopAndProcess] when the user finishes speaking.
  Future<void> startRecording() async {
    if (_busy) return;
    _busy = true;
    _isRecording = true;
    _cancelled = false;
    _emit(const TurnRecording());
    try {
      await _stt.recordAndTranscribe(); // starts mic, returns immediately
    } catch (e) {
      _isRecording = false;
      _busy = false;
      _emitError(e, 'stt');
    }
  }

  /// Stop recording, then run the full pipeline: STT → SLM → TTS.
  ///
  /// STT is loaded/unloaded directly (not via [ModelManager]) so that the
  /// SLM stays resident across turns. On a 6 GB device, STT (~500 MB) +
  /// SLM (~3.7 GB) ≈ 4.2 GB, which fits within the ~4.3 GB available.
  /// This avoids the 60-120s SLM reload that would otherwise happen
  /// every turn.
  Future<void> stopAndProcess() async {
    if (!_isRecording) return; // guard against spurious calls
    _isRecording = false;
    if (_cancelled) return;
    _busy = true;
    try {
      // 1. Stop mic
      await _stt.stopRecording();
      if (_cancelled) return;

      // 2. Transcribe — load STT directly, bypassing ModelManager
      _emit(const TurnTranscribing());
      // Yield so Flutter can rebuild the UI with "processing" state before
      // heavy STT model loading blocks the main-isolate event loop.
      await Future<void>.delayed(Duration.zero);
      final sttWatch = Stopwatch()..start();

      // Ensure SLM is loaded first (turn 1 enters here from idle).
      final phase = _modelManager.phase;
      if (phase is PipelineIdle || phase is PipelineError) {
        await _modelManager.transitionTo(ModelManagerTarget.slmReady);
        final afterLoad = _modelManager.phase;
        if (afterLoad is PipelineError) {
          _emitError(afterLoad.failure, 'slm');
          return;
        }
      }

      // Load STT alongside SLM (no ModelManager — avoids SLM unload).
      await _stt.loadModel();
      if (_cancelled) {
        await _stt.unloadModel();
        return;
      }

      final sttResult = await _stt.transcribeLastRecording();

      // Immediately free STT RAM for headroom.
      await _stt.unloadModel();

      sttWatch.stop();
      dev.log('[Benchmark] STT latency: ${sttWatch.elapsedMilliseconds}ms',
          name: 'seedsower.benchmark');
      if (_cancelled) return;

      if (sttResult.isEmpty) {
        _emit(const TurnSilenceDetected());
        return;
      }

      // Safety: check for injection in transcribed speech BEFORE surfacing to UI.
      final transcriptText = sttResult.text.trim();
      if (transcriptText.isNotEmpty &&
          _promptGuard.isPromptInjection(transcriptText)) {
        _emit(const TurnInjectionBlocked());
        return;
      }

      _emit(TurnTranscribed(text: transcriptText));

      // 3. Continue with SLM + TTS (SLM already loaded)
      await _processText(transcriptText);
    } catch (e) {
      _emitError(e, 'stt');
    } finally {
      _busy = false;
    }
  }

  // ------------------------------------------------------------------
  // Text input (skip STT)
  // ------------------------------------------------------------------

  /// Send a text message directly, skipping STT.
  Future<void> sendText(String text) async {
    if (_busy) return;
    _busy = true;
    _cancelled = false;
    try {
      await _processText(text);
    } finally {
      _busy = false;
    }
  }

  // ------------------------------------------------------------------
  // Control
  // ------------------------------------------------------------------

  /// Cancel the current turn. The pipeline will stop at the next
  /// checkpoint and emit no further events for this turn.
  void cancel() {
    _cancelled = true;
  }

  /// Change the system prompt for future turns.
  ///
  /// Strips injection tokens before storing.
  void setSystemPrompt(String prompt) {
    _systemPrompt = _promptGuard.stripInjectionTokens(prompt);
  }

  /// Clear the SLM conversation history.
  ///
  /// Audio files are intentionally NOT deleted here — they live in the app
  /// cache directory and persist across session switches so the user can still
  /// tap play on messages from a previously loaded session. Files are cleaned
  /// up only when the pipeline is disposed (app shutdown).
  ///
  /// Increments [_sessionGeneration] so that any in-flight background TTS
  /// synthesis (which captured the old generation) will detect the mismatch
  /// and discard its [TurnAudioReady] event instead of leaking it into the
  /// new session.
  void resetConversation() {
    _cancelled = true; // abort any in-flight synchronous pipeline step
    _sessionGeneration++; // invalidate in-flight background TTS synthesis
    _slm.resetChat();
    _turnCounter = 0;
    // Note: _ttsAudioPaths is cleared at dispose() only, not here.
    _cancelled = false; // ready for the next turn
    _busy = false;      // clear any stuck busy flag from a cancelled turn
    _isRecording = false;
  }

  /// Release all resources.
  Future<void> dispose() async {
    _cancelled = true;
    _cleanupTtsFiles();
    await _modelManager.shutdown();
    await _eventController.close();
  }

  // ------------------------------------------------------------------
  // Core pipeline: SLM → TTS
  // ------------------------------------------------------------------

  Future<void> _processText(String rawText) async {
    // Capture mutable fields before any await to avoid TOCTOU issues.
    final systemPrompt = _systemPrompt;

    // Assign a unique turn ID for this turn. The UI uses it to match the
    // eventual [TurnAudioReady] to the correct [AiMessage].
    _currentTurnId++;
    final turnId = _currentTurnId;

    // -- Safety: sanitize input --
    final sanitized = _contentFilter.sanitizeInput(rawText);
    if (_cancelled) return;

    // -- Safety: injection detection --
    if (_promptGuard.isPromptInjection(sanitized)) {
      _emit(const TurnInjectionBlocked());
      return;
    }

    // -- SLM phase --
    // On voice turns, SLM is already loaded by stopAndProcess().
    // On text turns, SLM may need to be loaded for the first time.
    final currentPhase = _modelManager.phase;
    if (currentPhase is! PipelineSlmReady && currentPhase is! PipelineSlmTtsReady) {
      try {
        await _modelManager.transitionTo(ModelManagerTarget.slmReady);
      } catch (e) {
        _emitError(e, 'slm');
        return;
      }
      final phase = _modelManager.phase;
      if (phase is PipelineError) {
        _emitError(phase.failure, 'slm');
        return;
      }
    }
    if (_cancelled) return;

    // Build safe system prompt, then optionally inject long-term memory.
    final safePrompt = _promptGuard.buildSystemPrompt(systemPrompt);
    final withMemory = await _withMemoryBlock(safePrompt);

    // Stream tokens
    final buffer = StringBuffer();
    final slmWatch = Stopwatch()..start();
    int firstTokenMs = -1;
    int tokenCount = 0;
    try {
      await for (final token in _slm.chat(sanitized, systemPrompt: withMemory)) {
        if (_cancelled) return;
        if (firstTokenMs < 0) {
          firstTokenMs = slmWatch.elapsedMilliseconds;
          dev.log('[Benchmark] SLM first token: ${firstTokenMs}ms',
              name: 'seedsower.benchmark');
        }
        tokenCount++;
        buffer.write(token);
        // Strip think blocks and [EN] tags from partial output before surfacing to UI.
        final safePartial = _contentFilter.stripThinkBlocks(buffer.toString());
        _emit(TurnGenerating(tokensSoFar: TextSegmenter.stripMarkdown(TextSegmenter.stripTagsPartial(safePartial))));
      }
    } catch (e) {
      _emitError(e, 'slm');
      return;
    }
    slmWatch.stop();
    final slmTotalMs = slmWatch.elapsedMilliseconds;
    final tokensPerSec = slmTotalMs > 0
        ? (tokenCount * 1000 / slmTotalMs).toStringAsFixed(1)
        : '?';
    dev.log(
        '[Benchmark] SLM total: ${slmTotalMs}ms | '
        'tokens: $tokenCount | speed: $tokensPerSec tok/s',
        name: 'seedsower.benchmark');
    if (_cancelled) return;

    // -- Safety: filter output --
    final fullResponse = buffer.toString();
    final filterResult = _contentFilter.filterOutput(fullResponse);

    if (filterResult.wasFiltered && filterResult.text.isEmpty) {
      // Output was fully blocked — UI layer resolves localized fallback string.
      _emit(const TurnOutputFiltered());
      _emit(const TurnComplete());
      return;
    }

    // Tagged text goes to TTS for per-segment routing (Kokoro for English,
    // Piper for Vietnamese). Display text has tags stripped for the UI.
    // Markdown is stripped from both paths — SLMs sometimes produce **bold**
    // despite being told not to, and TTS reads asterisks literally.
    final taggedText = TextSegmenter.stripMarkdown(filterResult.text);
    final displayText = TextSegmenter.stripTags(taggedText);

    _emit(TurnGenerated(
      fullResponse: displayText,
      wasFiltered: filterResult.wasFiltered,
      turnId: turnId,
    ));
    if (_cancelled) return;

    // Mark turn complete immediately so the user can keep chatting
    // while TTS synthesises in the background.
    _emit(const TurnComplete());

    // -- TTS phase (background) --
    // Run TTS without blocking the next user turn. Each turn's TTS runs
    // independently — no cancellation on new turns. Only session resets
    // (via _sessionGeneration) invalidate in-flight synthesis.
    unawaited(_synthesizeInBackground(taggedText, turnId));
  }

  /// Runs TTS synthesis and emits [TurnAudioReady] when done.
  ///
  /// When the response contains at least one substantial `[EN]...[/EN]` block
  /// followed by meaningful remainder text, synthesis is split at the first
  /// English block:
  ///
  /// 1. Part-1 (first EN block) → synthesised first → [TurnAudioReady] with
  ///    `isPartial: true` so the UI can start playback immediately.
  /// 2. Part-2 (rest) → synthesised next → both WAV files are merged into a
  ///    single final file → [TurnAudioFull] so the UI updates the stored path.
  ///
  /// If splitting is not useful (short EN text, no remainder, or no EN tags),
  /// the full text is synthesised in one pass and [TurnAudioReady] is emitted
  /// with `isPartial: false` (identical to original behaviour).
  ///
  /// Errors are silently swallowed — a missing play button is preferable
  /// to blocking the entire conversation turn on a TTS failure.
  Future<void> _synthesizeInBackground(
    String taggedText,
    int turnId,
  ) async {
    final capturedSession = _sessionGeneration;
    try {
      final ttsWatch = Stopwatch()..start();

      if (_modelManager.isTransitioning) {
        await _modelManager.phaseStream.first.catchError((_) => _modelManager.phase);
      }
      if (_cancelled || _sessionGeneration != capturedSession) return;

      try {
        await _modelManager.transitionTo(ModelManagerTarget.slmTtsReady);
      } on StateError {
        return;
      }
      if (_cancelled || _sessionGeneration != capturedSession) return;

      _audioCacheDir ??= await getApplicationCacheDirectory()
          .then((d) => '${d.path}/tts_audio');
      final audioDir = Directory(_audioCacheDir!);
      await audioDir.create(recursive: true);

      final (part1Text, part2Text) = TextSegmenter.splitAtFirstEnBlock(taggedText);

      if (part2Text == null) {
        // --- Single-pass (original behaviour) ---
        _turnCounter++;
        final audioPath = '${audioDir.path}/response_$_turnCounter.wav';
        _ttsAudioPaths.add(audioPath);

        await _tts.synthesizeToFile(taggedText, outputPath: audioPath);
        if (_cancelled || _sessionGeneration != capturedSession) return;

        ttsWatch.stop();
        dev.log('[Benchmark] TTS latency: ${ttsWatch.elapsedMilliseconds}ms',
            name: 'seedsower.benchmark');

        _emit(TurnAudioReady(audioPath: audioPath, turnId: turnId));
      } else {
        // --- Split-stream: emit part-1 early, merge after part-2 ---
        _turnCounter++;
        final part1Path = '${audioDir.path}/response_${_turnCounter}_p1.wav';
        _turnCounter++;
        final part2Path = '${audioDir.path}/response_${_turnCounter}_p2.wav';
        final mergedPath = '${audioDir.path}/response_${_turnCounter}_full.wav';
        _ttsAudioPaths
          ..add(part1Path)
          ..add(part2Path)
          ..add(mergedPath);

        // Synthesise part-1 and emit immediately for low-latency playback.
        await _tts.synthesizeToFile(part1Text, outputPath: part1Path);
        if (_cancelled || _sessionGeneration != capturedSession) return;

        dev.log(
          '[Benchmark] TTS part-1 latency: ${ttsWatch.elapsedMilliseconds}ms',
          name: 'seedsower.benchmark',
        );
        _emit(TurnAudioReady(
          audioPath: part1Path,
          turnId: turnId,
          isPartial: true,
        ));

        // Synthesise part-2 while part-1 is playing.
        await _tts.synthesizeToFile(part2Text, outputPath: part2Path);
        if (_cancelled || _sessionGeneration != capturedSession) return;

        // Merge both WAV files into one for persistent storage / replay.
        _mergeWavFiles(part1Path, part2Path, mergedPath);

        ttsWatch.stop();
        dev.log('[Benchmark] TTS full latency: ${ttsWatch.elapsedMilliseconds}ms',
            name: 'seedsower.benchmark');

        _emit(TurnAudioFull(audioPath: mergedPath, turnId: turnId));
      }
    } catch (e) {
      dev.log('[TTS background] synthesis failed: $e',
          name: 'seedsower.pipeline');
    }
  }

  /// Merges two mono 16-bit PCM WAV files ([a] and [b]) into [out].
  ///
  /// Both input files must have the same sample rate (they are produced by the
  /// same TTS engine in the same session, so this is guaranteed). The output
  /// file contains the concatenated PCM data with a valid RIFF/WAV header.
  ///
  /// Any I/O error is swallowed — the partial clip is still playable, and
  /// [TurnAudioFull] simply won't be emitted (the UI retains the partial path).
  static void _mergeWavFiles(String a, String b, String out) {
    try {
      final bytesA = File(a).readAsBytesSync();
      final bytesB = File(b).readAsBytesSync();

      // WAV layout: 44-byte header, then raw PCM data.
      const headerSize = 44;
      if (bytesA.length < headerSize || bytesB.length < headerSize) return;

      final dataA = bytesA.sublist(headerSize);
      final dataB = bytesB.sublist(headerSize);
      final totalData = dataA.length + dataB.length;

      // Copy header from file A and patch the two size fields.
      final header = Uint8List.fromList(bytesA.sublist(0, headerSize));
      // RIFF chunk size  (bytes 4–7)  = 36 + totalData
      _writeInt32LE(header, 4, 36 + totalData);
      // data chunk size  (bytes 40–43) = totalData
      _writeInt32LE(header, 40, totalData);

      final merged = Uint8List(headerSize + totalData)
        ..setAll(0, header)
        ..setAll(headerSize, dataA)
        ..setAll(headerSize + dataA.length, dataB);

      File(out).writeAsBytesSync(merged);
    } catch (e) {
      dev.log('[TTS] WAV merge failed: $e', name: 'seedsower.pipeline');
    }
  }

  static void _writeInt32LE(Uint8List buf, int offset, int value) {
    buf[offset]     = value & 0xFF;
    buf[offset + 1] = (value >> 8) & 0xFF;
    buf[offset + 2] = (value >> 16) & 0xFF;
    buf[offset + 3] = (value >> 24) & 0xFF;
  }

  // ------------------------------------------------------------------
  // Session restoration
  // ------------------------------------------------------------------

  /// Seeds llamadart's KV cache with a restored conversation history so the
  /// model has full context when the user continues the session.
  ///
  /// Called by [ChatNotifier.loadSession] after loading messages from the DB.
  Future<void> seedHistory(
    List<(String role, String text)> messages, {
    String? systemPrompt,
  }) async {
    // Model must be loaded before seeding.
    final phase = _modelManager.phase;
    if (phase is PipelineIdle || phase is PipelineError) {
      await _modelManager.transitionTo(ModelManagerTarget.slmReady);
    }
    if (_cancelled) return;

    final chatMessages = messages
        .map((m) => _chatMessageForSeed(m.$1, m.$2))
        .toList();
    await _slm.seedHistory(chatMessages, systemPrompt: systemPrompt);
  }

  /// Resynthesizes TTS audio for [text] and writes it to [outputPath].
  ///
  /// Called by [ChatNotifier] to restore missing audio for messages in a
  /// session that was interrupted before synthesis completed.
  ///
  /// Returns the [outputPath] on success, or throws if synthesis fails.
  /// Does NOT update the DB — callers are responsible for persisting the
  /// audio path after this completes successfully.
  Future<String> resynthesizeAudio(String text, String outputPath) async {
    final phase = _modelManager.phase;
    if (phase is PipelineIdle || phase is PipelineError) {
      await _modelManager.transitionTo(ModelManagerTarget.slmTtsReady);
    } else if (phase is PipelineSlmReady) {
      await _modelManager.transitionTo(ModelManagerTarget.slmTtsReady);
    }

    await _tts.synthesizeToFile(
      text,
      outputPath: outputPath,
    );
    return outputPath;
  }

  // ------------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------------

  /// Converts a (role, text) pair from the DB into a [ChatMessage] for
  /// [SlmRepository.seedHistory].
  ChatMessage _chatMessageForSeed(String role, String text) {
    if (role == 'student') {
      return StudentMessage(
        id: 'seed',
        text: text,
        timestamp: DateTime.now(),
      );
    }
    return AiMessage(
      id: 'seed',
      text: text,
      timestamp: DateTime.now(),
    );
  }

  /// Loads long-term memory and appends the `[STUDENT MEMORY]` block to
  /// [basePrompt]. Returns [basePrompt] unchanged when either the
  /// repository or the injector is missing (e.g. in unit tests) or when
  /// the load fails — memory must never block a turn.
  Future<String> _withMemoryBlock(String basePrompt) async {
    final repo = _memoryRepository;
    final injector = _memoryInjector;
    if (repo == null || injector == null) return basePrompt;
    try {
      final memory = await repo.load();
      return injector.buildSystemPrompt(basePrompt, memory);
    } catch (e) {
      dev.log(
        '[Memory] load failed, falling back to base prompt: $e',
        name: 'seedsower.memory',
      );
      return basePrompt;
    }
  }

  void _cleanupTtsFiles() {
    for (final path in _ttsAudioPaths) {
      final f = File(path);
      if (f.existsSync()) f.deleteSync();
    }
    _ttsAudioPaths.clear();
  }

  void _emit(ConversationTurnEvent event) {
    if (!_eventController.isClosed) {
      _eventController.add(event);
    }
  }

  void _emitError(Object error, String phase) {
    final failure = error is PipelineFailure
        ? error
        : switch (phase) {
            'stt' => SttFailed(error: error.toString()),
            'slm' => SlmFailed(error: error.toString()),
            'tts' => TtsFailed(error: error.toString()),
            _ => SttFailed(error: error.toString()),
          };
    _emit(TurnError(failure: failure, phase: phase));
  }
}
