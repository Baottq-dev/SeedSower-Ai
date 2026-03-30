import 'dart:async';

import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/features/ai_pipeline/data/repositories/cloud_slm_repository.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/slm_state.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/slm_repository.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_message.dart';
import 'package:seedsower_ai/features/onboarding/data/services/connectivity_service.dart';

/// Auto-switching [SlmRepository] that uses cloud when online and falls back
/// to on-device [SlmRepositoryImpl] when offline or all providers are exhausted.
///
/// **Partial-token caveat:** If cloud starts streaming tokens and then fails
/// mid-response (e.g., rate-limited after some tokens), the caller will have
/// already received partial tokens from cloud. The local fallback then
/// restarts generation from scratch, so the final output contains:
///   `<partial cloud tokens> + <full local response>`.
/// This is acceptable for MVP because [ConversationPipeline] concatenates all
/// tokens before passing to TTS / content filter. A future improvement could
/// buffer cloud tokens and only yield on success (sacrificing streaming latency
/// for atomicity).
class HybridSlmRepository implements SlmRepository {
  HybridSlmRepository({
    required CloudSlmRepository cloudRepository,
    required SlmRepository localRepository,
    required ConnectivityService connectivityService,
  })  : _cloud = cloudRepository,
        _local = localRepository,
        _connectivity = connectivityService;

  final CloudSlmRepository _cloud;
  final SlmRepository _local;
  final ConnectivityService _connectivity;

  final _stateController = StreamController<SlmState>.broadcast();
  SlmState _state = const SlmNotLoaded();

  /// Which backend is currently active.
  bool _usingCloud = false;

  /// Guard against concurrent transitions (e.g., two chat calls racing).
  bool _isTransitioning = false;

  @override
  SlmState get state => _state;

  @override
  Stream<SlmState> get stateStream => _stateController.stream;

  void _setState(SlmState newState) {
    _state = newState;
    if (!_stateController.isClosed) {
      _stateController.add(newState);
    }
  }

  /// Returns the currently active repository.
  SlmRepository get _active => _usingCloud ? _cloud : _local;

  @override
  Future<void> loadModel() async {
    final hasWifi = await _connectivity.hasConnection();

    if (hasWifi) {
      await _cloud.loadModel();
      _usingCloud = true;
      _setState(const SlmReady());
      print('[Hybrid] Online → using CLOUD');
    } else {
      print('[Hybrid] Offline → loading LOCAL model');
      _usingCloud = false;

      final sub = _local.stateStream.listen(_setState);
      try {
        await _local.loadModel();
        _setState(_local.state);
      } finally {
        await sub.cancel();
      }
    }
  }

  @override
  Future<void> unloadModel() async {
    await _cloud.unloadModel();
    await _local.unloadModel();
    _usingCloud = false;
    _setState(const SlmNotLoaded());
  }

  @override
  Stream<String> generateResponse(
    String prompt, {
    String? systemPrompt,
  }) async* {
    await _ensureBackendReady();

    if (_usingCloud) {
      var cloudSucceeded = false;
      try {
        await for (final token
            in _cloud.generateResponse(prompt, systemPrompt: systemPrompt)) {
          yield token;
        }
        cloudSucceeded = true;
        _syncState();
      } on AllProvidersExhausted {
        print('[Hybrid] Cloud exhausted on generateResponse, falling back to LOCAL');
        await _switchToLocal();
      }
      if (cloudSucceeded) return;
    }

    // Local fallback
    yield* _local.generateResponse(prompt, systemPrompt: systemPrompt);
    _syncState();
  }

  @override
  Stream<String> chat(String userMessage, {String? systemPrompt}) async* {
    await _ensureBackendReady();
    print('[Hybrid] chat → using ${_usingCloud ? "CLOUD" : "LOCAL"}');

    if (_usingCloud) {
      var cloudSucceeded = false;
      try {
        await for (final token
            in _cloud.chat(userMessage, systemPrompt: systemPrompt)) {
          yield token;
        }
        cloudSucceeded = true;
        _syncState();
      } on AllProvidersExhausted {
        print('[Hybrid] Cloud exhausted on chat, falling back to LOCAL');
        await _switchToLocal();
      }
      if (cloudSucceeded) return;
    }

    // Local fallback — replay the same user message
    print('[Hybrid] chat → LOCAL fallback');
    yield* _local.chat(userMessage, systemPrompt: systemPrompt);
    _syncState();
  }

  @override
  void resetChat() {
    _cloud.resetChat();
    _local.resetChat();
  }

  @override
  Future<void> seedHistory(List<ChatMessage> messages, {String? systemPrompt}) async {
    // Seed both backends so context is available regardless of which is active.
    await _cloud.seedHistory(messages, systemPrompt: systemPrompt);
    await _local.seedHistory(messages, systemPrompt: systemPrompt);
  }

  @override
  Future<void> dispose() async {
    await _cloud.dispose();
    await _local.dispose();
    _setState(const SlmNotLoaded());
    await _stateController.close();
  }

  /// Checks connectivity each turn and switches backend if needed.
  Future<void> _ensureBackendReady() async {
    final hasConnection = await _connectivity.hasConnection();

    if (hasConnection && !_usingCloud) {
      print('[Hybrid] Connection restored → switching to CLOUD');
      await _cloud.loadModel();
      _usingCloud = true;
      _setState(const SlmReady());
    } else if (!hasConnection && _usingCloud) {
      print('[Hybrid] Connection lost → switching to LOCAL');
      await _switchToLocal();
    }
  }

  /// Switches from cloud to local, loading the model if needed.
  ///
  /// Guarded against concurrent invocations — if another call is already
  /// transitioning, this one waits until it finishes.
  Future<void> _switchToLocal() async {
    if (_isTransitioning) {
      // Another call is already switching — wait for it
      await _local.stateStream.firstWhere((s) => s is SlmReady || s is SlmError);
      return;
    }
    _isTransitioning = true;
    try {
      _usingCloud = false;

      if (_local.state is! SlmReady) {
        _setState(const SlmLoading());
        print('[Hybrid] Loading LOCAL model for fallback...');

        final sub = _local.stateStream.listen(_setState);
        try {
          await _local.loadModel();
          _setState(_local.state);
        } finally {
          await sub.cancel();
        }
      }
    } finally {
      _isTransitioning = false;
    }
  }

  /// Syncs the hybrid state from the currently active backend.
  void _syncState() {
    _setState(_active.state);
  }
}
