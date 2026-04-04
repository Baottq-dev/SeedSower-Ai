import 'dart:async';
import 'dart:typed_data';

import 'package:seedsower_ai/features/ai_pipeline/domain/models/slm_state.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/stt_result.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/stt_state.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/models/tts_state.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/slm_repository.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/stt_repository.dart';
import 'package:seedsower_ai/features/ai_pipeline/domain/repositories/tts_repository.dart';
import 'package:seedsower_ai/features/conversation/domain/models/chat_message.dart';

/// Tại sao cần các fake repositories này?
///
/// ConversationPipeline thật cần SttRepository, SlmRepository, TtsRepository.
/// Mỗi repository thật cần file model AI (~GB) và native FFI (sherpa_onnx,
/// llamadart) không thể chạy trong integration test environment.
///
/// Fake repositories:
/// - Implement đúng abstract interface
/// - Không load file thật, không gọi native code
/// - Trả về kết quả ngay lập tức (instant response)
/// - Cho phép integration tests chạy trên bất kỳ máy nào

// ---------------------------------------------------------------------------
// Fake STT Repository
// ---------------------------------------------------------------------------

/// STT giả: transcribe luôn trả về "Hello, how are you?"
class FakeSttRepository implements SttRepository {
  final _stateController = StreamController<SttState>.broadcast();
  SttState _state = const SttNotLoaded();

  @override
  SttState get state => _state;

  @override
  Stream<SttState> get stateStream => _stateController.stream;

  @override
  Future<void> loadModel() async {
    _state = const SttReady();
    _stateController.add(_state);
  }

  @override
  Future<void> unloadModel() async {
    _state = const SttNotLoaded();
    _stateController.add(_state);
  }

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<SttResult> recordAndTranscribe() async {
    _state = const SttListening();
    _stateController.add(_state);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    _state = const SttProcessing();
    _stateController.add(_state);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    _state = const SttReady();
    _stateController.add(_state);
    return const SttResult(text: 'Hello, how are you?', durationMs: 1500);
  }

  @override
  Future<void> stopRecording() async {}

  @override
  Future<SttResult> transcribeLastRecording() async {
    return const SttResult(text: 'Hello, how are you?', durationMs: 1500);
  }

  @override
  Future<void> dispose() async {
    await _stateController.close();
  }
}

// ---------------------------------------------------------------------------
// Fake SLM Repository
// ---------------------------------------------------------------------------

/// SLM giả: chat luôn stream ra "Xin chào! Tôi là SeedSower AI."
class FakeSlmRepository implements SlmRepository {
  final _stateController = StreamController<SlmState>.broadcast();
  SlmState _state = const SlmNotLoaded();

  @override
  SlmState get state => _state;

  @override
  Stream<SlmState> get stateStream => _stateController.stream;

  @override
  Future<void> loadModel() async {
    _state = const SlmReady();
    _stateController.add(_state);
  }

  @override
  Future<void> unloadModel() async {
    _state = const SlmNotLoaded();
    _stateController.add(_state);
  }

  @override
  Stream<String> generateResponse(String prompt, {String? systemPrompt}) {
    return Stream.fromIterable(['Xin chào! ', 'Tôi là ', 'SeedSower AI.']);
  }

  @override
  Stream<String> chat(String userMessage, {String? systemPrompt}) {
    return Stream.fromIterable(['Xin chào! ', 'Tôi là ', 'SeedSower AI.']);
  }

  @override
  void resetChat() {}

  @override
  Future<void> seedHistory(List<ChatMessage> messages, {String? systemPrompt}) async {}

  @override
  Future<void> dispose() async {
    await _stateController.close();
  }
}

// ---------------------------------------------------------------------------
// Fake TTS Repository
// ---------------------------------------------------------------------------

/// TTS giả: synthesize trả về audio rỗng ngay lập tức.
class FakeTtsRepository implements TtsRepository {
  final _stateController = StreamController<TtsState>.broadcast();
  TtsState _state = const TtsNotLoaded();

  @override
  TtsState get state => _state;

  @override
  Stream<TtsState> get stateStream => _stateController.stream;

  @override
  Future<void> loadModel() async {
    _state = const TtsReady();
    _stateController.add(_state);
  }

  @override
  Future<void> unloadModel() async {
    _state = const TtsNotLoaded();
    _stateController.add(_state);
  }

  @override
  (Float32List, int) synthesize(
    String text, {
    int speakerId = 0,
    double speed = 1.0,
  }) {
    // Trả về audio rỗng (1 sample silent)
    return (Float32List.fromList([0.0]), 24000);
  }

  @override
  Future<String> synthesizeToFile(
    String text, {
    int speakerId = 0,
    double speed = 1.0,
    required String outputPath,
  }) async {
    // Không tạo file thật — trả về path giả
    return outputPath;
  }

  @override
  int get numSpeakers => 1;

  @override
  int get sampleRate => 24000;

  @override
  Future<void> dispose() async {
    await _stateController.close();
  }
}
