import 'dart:async';

import 'package:seedsower_ai/core/constants/app_constants.dart';
import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/pipeline_phase.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/slm_repository.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/stt_repository.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/tts_repository.dart';

/// Target phases that callers can request from [ModelManager].
enum ModelManagerTarget { idle, sttReady, slmReady, slmTtsReady }

/// Finite-state machine that manages which AI models are loaded in memory.
///
/// Ensures only compatible models coexist:
/// - Whisper (~500 MB) and Qwen (~3.7 GB) **cannot** coexist on a 6 GB device.
/// - Kokoro (~150 MB) **can** coexist with Qwen (~3.85 GB total).
///
/// All transitions are strictly sequential with a GC delay between
/// unloading one large model and loading another.
class ModelManager {
  ModelManager({
    required SttRepository sttRepository,
    required SlmRepository slmRepository,
    required TtsRepository ttsRepository,
    Duration gcDelay = AppConstants.gcDelayBetweenModels,
    Duration loadTimeout = AppConstants.modelLoadTimeout,
  })  : _stt = sttRepository,
        _slm = slmRepository,
        _tts = ttsRepository,
        _gcDelay = gcDelay,
        _loadTimeout = loadTimeout;

  final SttRepository _stt;
  final SlmRepository _slm;
  final TtsRepository _tts;
  final Duration _gcDelay;
  final Duration _loadTimeout;

  PipelinePhase _phase = const PipelineIdle();
  bool _transitioning = false;

  final _phaseController = StreamController<PipelinePhase>.broadcast();

  /// Current phase.
  PipelinePhase get phase => _phase;

  /// Broadcast stream of phase changes.
  Stream<PipelinePhase> get phaseStream => _phaseController.stream;

  /// Whether a transition is currently in progress.
  bool get isTransitioning => _transitioning;

  // ------------------------------------------------------------------
  // Public API
  // ------------------------------------------------------------------

  /// Transition to [target].
  ///
  /// Automatically handles unloading conflicting models, GC delays, and
  /// loading the requested models. No-op if already at [target].
  ///
  /// Throws [StateError] if a transition is already in progress.
  Future<void> transitionTo(ModelManagerTarget target) async {
    if (_transitioning) {
      throw StateError('ModelManager: transition already in progress');
    }

    final current = _phase;

    // No-op if already at target.
    if (_isAtTarget(target)) return;

    _transitioning = true;
    try {
      await _executeTransition(current, target);
    } catch (e) {
      // If we emitted PipelineError inside _executeTransition, the state
      // is already set. Otherwise wrap unexpected errors.
      if (_phase is! PipelineError) {
        _setPhase(PipelineError(
          failure: PipelineTimeout(
            phase: target.name,
            duration: _loadTimeout,
          ),
          lastStable: _lastStablePhase(current),
        ));
      }
    } finally {
      _transitioning = false;
    }
  }

  /// Unload all models and return to [PipelineIdle].
  Future<void> shutdown() async {
    _transitioning = true;
    try {
      await _unloadAll();
      _setPhase(const PipelineIdle());
    } finally {
      _transitioning = false;
    }
  }

  /// Release all resources. The manager is unusable after this call.
  Future<void> dispose() async {
    await shutdown();
    await _phaseController.close();
  }

  // ------------------------------------------------------------------
  // Transition logic
  // ------------------------------------------------------------------

  Future<void> _executeTransition(
    PipelinePhase current,
    ModelManagerTarget target,
  ) async {
    switch (target) {
      case ModelManagerTarget.idle:
        await _unloadAll();
        _setPhase(const PipelineIdle());

      case ModelManagerTarget.sttReady:
        await _transitionToSttReady(current);

      case ModelManagerTarget.slmReady:
        await _transitionToSlmReady(current);

      case ModelManagerTarget.slmTtsReady:
        await _transitionToSlmTtsReady(current);
    }
  }

  Future<void> _transitionToSttReady(PipelinePhase current) async {
    final lastStable = _lastStablePhase(current);

    // Unload TTS if loaded.
    if (current is PipelineSlmTtsReady) {
      await _unloadTts();
    }

    // Unload SLM if loaded (cannot coexist with Whisper on 6 GB).
    if (current is PipelineSlmReady || current is PipelineSlmTtsReady) {
      await _unloadSlm();
      await Future<void>.delayed(_gcDelay);
    }

    // Load STT.
    _setPhase(const PipelineSttLoading());
    try {
      await _stt.loadModel().timeout(_loadTimeout);
    } catch (e) {
      _setPhase(PipelineError(
        failure: _failureFrom(e, 'stt'),
        lastStable: lastStable,
      ));
      return;
    }
    _setPhase(const PipelineSttReady());
  }

  Future<void> _transitionToSlmReady(PipelinePhase current) async {
    final lastStable = _lastStablePhase(current);

    // From SlmTtsReady: just unload TTS.
    if (current is PipelineSlmTtsReady) {
      await _unloadTts();
      _setPhase(const PipelineSlmReady());
      return;
    }

    // Unload STT if loaded.
    if (current is PipelineSttReady) {
      await _unloadStt();
      await Future<void>.delayed(_gcDelay);
    }

    // Load SLM.
    _setPhase(const PipelineSlmLoading());
    try {
      await _slm.loadModel().timeout(_loadTimeout);
    } catch (e) {
      _setPhase(PipelineError(
        failure: _failureFrom(e, 'slm'),
        lastStable: lastStable,
      ));
      return;
    }
    _setPhase(const PipelineSlmReady());
  }

  Future<void> _transitionToSlmTtsReady(PipelinePhase current) async {
    final lastStable = _lastStablePhase(current);

    // If SLM not loaded yet, load it first.
    if (current is! PipelineSlmReady && current is! PipelineSlmTtsReady) {
      await _transitionToSlmReady(current);
      // Check if SLM load failed.
      if (_phase is PipelineError) return;
    }

    // If already at SlmTtsReady, no-op (handled by _isAtTarget).
    if (_phase is PipelineSlmTtsReady) return;

    // Load TTS alongside SLM.
    _setPhase(const PipelineTtsLoading());
    try {
      await _tts.loadModel().timeout(_loadTimeout);
    } catch (e) {
      _setPhase(PipelineError(
        failure: _failureFrom(e, 'tts'),
        lastStable: lastStable,
      ));
      return;
    }
    _setPhase(const PipelineSlmTtsReady());
  }

  // ------------------------------------------------------------------
  // Unload helpers
  // ------------------------------------------------------------------

  Future<void> _unloadStt() async {
    await _stt.unloadModel();
  }

  Future<void> _unloadSlm() async {
    await _slm.unloadModel();
  }

  Future<void> _unloadTts() async {
    await _tts.unloadModel();
  }

  Future<void> _unloadAll() async {
    // Order: TTS first (smallest), then SLM, then STT.
    await _unloadTts();
    await _unloadSlm();
    await _unloadStt();
  }

  // ------------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------------

  bool _isAtTarget(ModelManagerTarget target) => switch (target) {
        ModelManagerTarget.idle => _phase is PipelineIdle,
        ModelManagerTarget.sttReady => _phase is PipelineSttReady,
        ModelManagerTarget.slmReady => _phase is PipelineSlmReady,
        ModelManagerTarget.slmTtsReady => _phase is PipelineSlmTtsReady,
      };

  void _setPhase(PipelinePhase next) {
    _phase = next;
    if (!_phaseController.isClosed) {
      _phaseController.add(next);
    }
  }

  /// Extracts the last stable (non-loading, non-error) phase.
  PipelinePhase _lastStablePhase(PipelinePhase current) => switch (current) {
        PipelineIdle() => current,
        PipelineSttReady() => current,
        PipelineSlmReady() => current,
        PipelineSlmTtsReady() => current,
        PipelineError(:final lastStable) => lastStable,
        _ => const PipelineIdle(),
      };

  PipelineFailure _failureFrom(Object error, String phase) {
    if (error is TimeoutException) {
      return PipelineTimeout(phase: phase, duration: _loadTimeout);
    }
    return switch (phase) {
      'stt' => SttFailed(error: error.toString()),
      'slm' => SlmFailed(error: error.toString()),
      'tts' => TtsFailed(error: error.toString()),
      _ => SttFailed(error: error.toString()),
    };
  }
}
