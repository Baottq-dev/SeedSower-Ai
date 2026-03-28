import 'dart:async';
import 'dart:developer' as dev;
import 'dart:io';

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

  String _systemPrompt;
  bool _busy = false;
  bool _isRecording = false;
  bool _cancelled = false;
  int _turnCounter = 0;
  final _ttsAudioPaths = <String>[];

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
    await _stt.recordAndTranscribe(); // starts mic, returns immediately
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
        _emit(const TurnError(
          failure: SttFailed(error: 'No speech detected'),
          phase: 'stt',
        ));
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

  /// Clear the SLM conversation history and delete cached TTS audio files.
  void resetConversation() {
    _slm.resetChat();
    _turnCounter = 0;
    _cleanupTtsFiles();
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
        _emit(TurnGenerating(tokensSoFar: TextSegmenter.stripTagsPartial(safePartial)));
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

    // Tagged text goes to TTS for per-segment routing.
    // Display text has [EN]...[/EN] stripped so the user sees clean prose.
    final taggedText = filterResult.text;
    final displayText = TextSegmenter.stripTags(taggedText);

    _emit(TurnGenerated(
      fullResponse: displayText,
      wasFiltered: filterResult.wasFiltered,
    ));
    if (_cancelled) return;

    // Mark turn complete immediately so the user can keep chatting
    // while TTS synthesises in the background.
    _emit(const TurnComplete());

    // -- TTS phase (background) --
    // Run TTS without blocking the next user turn.
    unawaited(_synthesizeInBackground(taggedText));
  }

  /// Runs TTS synthesis and emits [TurnAudioReady] when done.
  ///
  /// Errors are silently swallowed — a missing play button is preferable
  /// to blocking the entire conversation turn on a TTS failure.
  Future<void> _synthesizeInBackground(String taggedText) async {
    try {
      final ttsWatch = Stopwatch()..start();

      // Only transition if ModelManager is not busy with the next turn.
      if (!_modelManager.isTransitioning) {
        await _modelManager.transitionTo(ModelManagerTarget.slmTtsReady);
      }

      final tempDir = await Directory.systemTemp.createTemp('tts_');
      _turnCounter++;
      final audioPath = '${tempDir.path}/response_$_turnCounter.wav';
      _ttsAudioPaths.add(audioPath);

      await _tts.synthesizeToFile(
        taggedText,
        outputPath: audioPath,
      );

      ttsWatch.stop();
      dev.log('[Benchmark] TTS latency: ${ttsWatch.elapsedMilliseconds}ms',
          name: 'seedsower.benchmark');

      _emit(TurnAudioReady(audioPath: audioPath));
    } catch (e) {
      dev.log('[TTS background] synthesis failed: $e',
          name: 'seedsower.pipeline');
    }
  }

  // ------------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------------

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
