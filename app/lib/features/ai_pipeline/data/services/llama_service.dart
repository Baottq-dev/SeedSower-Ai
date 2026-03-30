import 'dart:async';
import 'dart:convert';
import 'dart:developer' as dev;

import 'package:llamadart/llamadart.dart';
import 'package:seedsower_ai/core/constants/app_constants.dart';
import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/slm_state.dart';

/// Wraps [LlamaEngine] + [ChatSession] for on-device SLM inference.
///
/// Manages model lifecycle (load / unload), exposes a streaming chat
/// interface, and strips residual `<think>` blocks from Qwen3 output.
class LlamaService {
  /// Creates a [LlamaService].
  ///
  /// Pass a custom [engine] for testing; otherwise one is created lazily
  /// on [loadModel].
  LlamaService({LlamaEngine? engine}) : _engine = engine;

  LlamaEngine? _engine;
  ChatSession? _session;

  final _stateController = StreamController<SlmState>.broadcast();

  SlmState _state = const SlmNotLoaded();

  /// Current state.
  SlmState get state => _state;

  /// Broadcast stream of state changes.
  Stream<SlmState> get stateStream => _stateController.stream;

  // ------------------------------------------------------------------
  // Model lifecycle
  // ------------------------------------------------------------------

  /// Loads a GGUF model from [modelPath].
  ///
  /// [contextSize] maps to llama.cpp `n_ctx`.
  /// [gpuLayers] controls GPU offloading (0 = CPU only).
  /// [batchSize] is the prompt evaluation batch size.
  Future<void> loadModel(
    String modelPath, {
    int contextSize = 4096,
    int gpuLayers = 0,
    int batchSize = 512,
  }) async {
    _setState(const SlmLoading());
    final watch = Stopwatch()..start();
    dev.log(
      '[Benchmark] SLM loadModel start: ctx=$contextSize gpu=$gpuLayers',
      name: 'seedsower.benchmark',
    );
    try {
      _engine ??= LlamaEngine(LlamaBackend());
      await _engine!.loadModel(
        modelPath,
        modelParams: ModelParams(
          contextSize: contextSize,
          gpuLayers: gpuLayers,
          batchSize: batchSize,
        ),
      );
      _session = null; // reset any previous session
      watch.stop();
      dev.log(
        '[Benchmark] SLM loaded in ${watch.elapsedMilliseconds}ms',
        name: 'seedsower.benchmark',
      );
      _setState(const SlmReady());
    } on LlamaException catch (e) {
      _setState(SlmError(failure: SlmFailed(error: e.message)));
      rethrow;
    } catch (e) {
      _setState(SlmError(failure: SlmFailed(error: e.toString())));
      rethrow;
    }
  }

  /// Unloads the current model and frees native memory.
  Future<void> unloadModel() async {
    _session = null;
    if (_engine != null) {
      await _engine!.unloadModel();
    }
    _setState(const SlmNotLoaded());
  }

  // ------------------------------------------------------------------
  // Generation
  // ------------------------------------------------------------------

  /// Streams generated tokens for a single-turn [prompt].
  ///
  /// No conversation history is maintained.  Useful for one-shot tasks
  /// like grammar correction.
  Stream<String> generateStream(
    String prompt, {
    String? systemPrompt,
    double temperature = AppConstants.slmDefaultTemperature,
    int maxTokens = AppConstants.slmDefaultMaxTokens,
    double topP = AppConstants.slmDefaultTopP,
    List<String>? stopSequences,
  }) async* {
    _ensureReady();
    _setState(const SlmGenerating(tokensGenerated: 0));

    final messages = <LlamaChatMessage>[
      if (systemPrompt != null)
        LlamaChatMessage.fromText(
          role: LlamaChatRole.system,
          text: systemPrompt,
        ),
      LlamaChatMessage.fromText(role: LlamaChatRole.user, text: prompt),
    ];

    final params = GenerationParams(
      temp: temperature,
      maxTokens: maxTokens,
      topP: topP,
      stopSequences: stopSequences ?? const [],
    );

    var tokenCount = 0;
    try {
      await for (final chunk in _engine!.create(
        messages,
        params: params,
        enableThinking: false,
      )) {
        final content = chunk.choices.first.delta.content;
        if (content != null && content.isNotEmpty) {
          tokenCount++;
          _setState(SlmGenerating(tokensGenerated: tokenCount));
          yield content;
        }
      }
      _setState(const SlmReady());
    } on LlamaException catch (e) {
      _setState(SlmError(failure: SlmFailed(error: e.message)));
      rethrow;
    } catch (e) {
      _setState(SlmError(failure: SlmFailed(error: e.toString())));
      rethrow;
    }
  }

  /// Multi-turn chat that accumulates history via [ChatSession].
  ///
  /// The [systemPrompt] is only applied when creating a new session or
  /// when it differs from the current one.
  ///
  /// [topP] overrides nucleus sampling threshold (default 0.9 per llamadart;
  /// use [AppConstants.slmLocalTopP] = 0.8 for Qwen3-0.6B non-thinking mode).
  ///
  /// [repeatPenalty] overrides the repeat penalty applied to already-generated
  /// tokens (maps to llama.cpp `penalty_repeat`). Increase to 1.3-1.5 to
  /// reduce echoing in quantized small models.
  Stream<String> chat(
    String userMessage, {
    String? systemPrompt,
    double temperature = AppConstants.slmDefaultTemperature,
    int maxTokens = AppConstants.slmDefaultMaxTokens,
    double topP = AppConstants.slmDefaultTopP,
    double repeatPenalty = 1.1,
  }) async* {
    _ensureReady();
    _setState(const SlmGenerating(tokensGenerated: 0));

    _session ??= ChatSession(_engine!);
    if (systemPrompt != null) {
      _session!.systemPrompt = systemPrompt;
    }

    final params = GenerationParams(
      temp: temperature,
      maxTokens: maxTokens,
      topP: topP,
      penalty: repeatPenalty,
    );

    var tokenCount = 0;
    // Byte buffer for recovering UTF-8 sequences split across token boundaries.
    // llamadart may pass raw UTF-8 bytes as Latin-1 code units when the
    // underlying llama.cpp token piece is a partial multi-byte sequence.
    final byteBuffer = <int>[];
    try {
      await for (final chunk in _session!.create(
        [LlamaTextContent(userMessage)],
        params: params,
        enableThinking: false,
      )) {
        final content = chunk.choices.first.delta.content;
        if (content != null && content.isNotEmpty) {
          tokenCount++;
          _setState(SlmGenerating(tokensGenerated: tokenCount));
          final decoded = _decodeToken(content, byteBuffer);
          if (decoded.isNotEmpty) yield decoded;
        }
      }
      // Flush any remaining bytes in the buffer.
      if (byteBuffer.isNotEmpty) {
        final flushed = _flushByteBuffer(byteBuffer);
        if (flushed.isNotEmpty) yield flushed;
      }
      _setState(const SlmReady());
    } on LlamaException catch (e) {
      _setState(SlmError(failure: SlmFailed(error: e.message)));
      rethrow;
    } catch (e) {
      _setState(SlmError(failure: SlmFailed(error: e.toString())));
      rethrow;
    }
  }

  /// Clears conversation history while keeping the model loaded.
  void resetChatHistory() {
    _session?.reset();
  }

  // ------------------------------------------------------------------
  // Cleanup
  // ------------------------------------------------------------------

  /// Releases all resources.  The service is unusable after this call.
  Future<void> dispose() async {
    _session = null;
    if (_engine != null) {
      await _engine!.dispose();
      _engine = null;
    }
    _setState(const SlmNotLoaded());
    await _stateController.close();
  }

  // ------------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------------

  void _setState(SlmState next) {
    _state = next;
    if (!_stateController.isClosed) {
      _stateController.add(next);
    }
  }

  void _ensureReady() {
    if (_engine == null || !_engine!.isReady) {
      throw LlamaStateException('Model not loaded');
    }
  }

  /// Strips residual `<think>…</think>` blocks that may leak through
  /// even with `enableThinking: false`.
  static String stripThinkingBlocks(String text) {
    return text.replaceAll(RegExp(r'<think>[\s\S]*?</think>'), '').trim();
  }

  // ------------------------------------------------------------------
  // UTF-8 recovery helpers
  // ------------------------------------------------------------------

  /// Attempts to recover properly-decoded UTF-8 text from a token [content]
  /// string that may contain raw UTF-8 bytes misinterpreted as Latin-1
  /// code units (e.g. when llamadart passes byte values 0x80–0xFF as
  /// individual Dart code units rather than decoding them as UTF-8).
  ///
  /// - If all code units are ASCII (≤ 0x7F): return as-is (no recovery needed).
  /// - If any code unit exceeds 0xFF: already proper Unicode, return as-is.
  /// - If code units in 0x80–0xFF form valid UTF-8 multi-byte sequences:
  ///   treat as raw bytes and attempt recovery.
  /// - Otherwise (e.g. isolated Latin Extended-A chars like à = U+00E0
  ///   not followed by valid continuation bytes): already decoded Unicode,
  ///   return as-is.
  String _decodeToken(String content, List<int> byteBuffer) {
    final units = content.codeUnits;

    // Fast path: pure ASCII — no encoding issue possible.
    if (units.every((cu) => cu <= 0x7F)) {
      if (byteBuffer.isNotEmpty) {
        // ASCII token terminates any pending byte sequence.
        final flushed = _flushByteBuffer(byteBuffer);
        return flushed + content;
      }
      return content;
    }

    // If any code unit is above 0xFF, llamadart already produced proper Unicode.
    // This happens on some Android JVMs when byte values 0x80–0x9F are decoded
    // via Windows-1252 (e.g. 0x87 → U+2021 †) instead of Latin-1.
    if (units.any((cu) => cu > 0xFF)) {
      if (byteBuffer.isNotEmpty) {
        // The buffer may hold orphaned lead/continuation bytes from a split
        // multi-byte sequence (e.g. [0xE1, 0xBB] waiting for 0x87).
        // _flushByteBuffer returns '' for incomplete sequences but does NOT
        // clear the buffer, so those bytes would corrupt future tokens.
        // Discard them: they cannot be recovered since the continuation byte
        // was already decoded as a high Unicode code point.
        final flushed = _flushByteBuffer(byteBuffer);
        byteBuffer.clear(); // prevent orphaned bytes from cascading
        return flushed + content;
      }
      return content;
    }

    // All code units are in 0x00–0xFF.
    //
    // CRITICAL: if we already have buffered bytes (we're in the middle of a
    // multi-byte UTF-8 sequence), the current token's code units MUST be
    // treated as continuations — even if they are continuation bytes like
    // [0xBA, 0xB9] that fail the lead-byte check in _looksLikeRawUtf8Bytes.
    // This handles sequences split across three or more tokens.
    if (byteBuffer.isNotEmpty) {
      byteBuffer.addAll(units);
      return _flushByteBuffer(byteBuffer);
    }

    // No buffered bytes yet. Determine if this token looks like raw UTF-8.
    // If yes, start buffering. If no (e.g. Latin Extended-A like à = U+00E0
    // not followed by valid continuation bytes), treat as decoded Unicode.
    if (_looksLikeRawUtf8Bytes(units)) {
      byteBuffer.addAll(units);
      return _flushByteBuffer(byteBuffer);
    }

    return content;
  }

  /// Flushes complete UTF-8 sequences from [buffer], leaving any trailing
  /// incomplete sequence in place for the next token.
  String _flushByteBuffer(List<int> buffer) {
    final completeEnd = _findCompleteUtf8End(buffer);
    if (completeEnd == 0) return ''; // nothing complete yet

    final completeBytes = buffer.sublist(0, completeEnd);
    buffer.removeRange(0, completeEnd);

    try {
      return utf8.decode(completeBytes);
    } catch (_) {
      // If decoding still fails, return a replacement to avoid data loss.
      return utf8.decode(completeBytes, allowMalformed: true);
    }
  }

  /// Returns true if [units] (values 0x00–0xFF) look like raw UTF-8 bytes
  /// rather than already-decoded Unicode.
  ///
  /// Strategy: scan the units as if they were bytes. If every non-ASCII unit
  /// (0x80–0xFF) is part of a valid UTF-8 multi-byte sequence (lead byte
  /// followed by the required continuation bytes in 0x80–0xBF), treat the
  /// whole string as raw bytes. A partial (incomplete) final sequence is
  /// allowed — that just means the sequence spans the next token.
  ///
  /// If any high byte appears in an invalid position (e.g. 0xE0 followed by
  /// a byte that isn't a valid continuation), the string is already valid
  /// Unicode and should pass through as-is.
  bool _looksLikeRawUtf8Bytes(List<int> units) {
    var completedMultibyte = 0; // count of fully verified multi-byte sequences
    var i = 0;
    while (i < units.length) {
      final b = units[i];
      if (b <= 0x7F) {
        i++;
        continue;
      }
      // Determine expected sequence length.
      int seqLen;
      if (b & 0xE0 == 0xC0) {
        seqLen = 2;
      } else if (b & 0xF0 == 0xE0) {
        seqLen = 3;
      } else if (b & 0xF8 == 0xF0) {
        seqLen = 4;
      } else {
        // Continuation byte (0x80–0xBF) or invalid (0xF8–0xFF) at lead
        // position — not valid UTF-8 byte sequence start.
        return false;
      }
      // Check continuation bytes (0x80–0xBF).
      var complete = true;
      for (var j = 1; j < seqLen; j++) {
        if (i + j >= units.length) {
          // Incomplete tail — the sequence spans the next token.
          // Always buffer: a lone lead byte like [0xE1] at the end is a
          // raw UTF-8 byte-fallback token from llama.cpp, not a decoded
          // Latin-1 character (decoded Latin-1 would arrive as the full
          // multi-byte sequence, e.g. à = [0xC3, 0xA0], not just [0xE0]).
          return true;
        }
        if (units[i + j] & 0xC0 != 0x80) return false; // invalid continuation
      }
      if (complete) completedMultibyte++;
      i += seqLen;
    }
    return completedMultibyte > 0;
  }

  /// Returns the index up to which [bytes] forms complete UTF-8 sequences.
  ///
  /// UTF-8 byte length by leading bits:
  ///   0xxxxxxx → 1 byte (ASCII)
  ///   110xxxxx → 2 bytes
  ///   1110xxxx → 3 bytes
  ///   11110xxx → 4 bytes
  ///   10xxxxxx → continuation byte (not a start)
  int _findCompleteUtf8End(List<int> bytes) {
    var i = 0;
    var lastCompleteEnd = 0;
    while (i < bytes.length) {
      final b = bytes[i];
      int seqLen;
      if (b & 0x80 == 0) {
        seqLen = 1;
      } else if (b & 0xE0 == 0xC0) {
        seqLen = 2;
      } else if (b & 0xF0 == 0xE0) {
        seqLen = 3;
      } else if (b & 0xF8 == 0xF0) {
        seqLen = 4;
      } else {
        // Unexpected continuation or invalid byte — treat as 1-byte unit.
        seqLen = 1;
      }

      if (i + seqLen > bytes.length) break; // incomplete sequence at end
      lastCompleteEnd = i + seqLen;
      i += seqLen;
    }
    return lastCompleteEnd;
  }
}
