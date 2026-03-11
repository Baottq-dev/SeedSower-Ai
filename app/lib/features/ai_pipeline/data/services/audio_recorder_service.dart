import 'dart:async';

import 'package:record/record.dart';

/// Wraps the `record` package for microphone capture.
///
/// Records WAV audio at 16 kHz, 16-bit, mono — the format required
/// by Whisper via sherpa_onnx.
class AudioRecorderService {
  AudioRecorderService({AudioRecorder? recorder})
      : _recorder = recorder ?? AudioRecorder();

  final AudioRecorder _recorder;

  bool _isRecording = false;

  /// Whether the recorder is currently capturing audio.
  bool get isRecording => _isRecording;

  // ------------------------------------------------------------------
  // Permissions
  // ------------------------------------------------------------------

  /// Returns `true` if microphone permission is granted.
  Future<bool> hasPermission() => _recorder.hasPermission();

  // ------------------------------------------------------------------
  // Recording
  // ------------------------------------------------------------------

  /// Starts recording to [outputPath] as WAV (16 kHz, mono, 16-bit PCM).
  Future<void> startRecording(String outputPath) async {
    const config = RecordConfig(
      encoder: AudioEncoder.wav,
      sampleRate: 16000,
      numChannels: 1,
      bitRate: 256000,
    );

    await _recorder.start(config, path: outputPath);
    _isRecording = true;
  }

  /// Stops recording and returns the file path of the recorded WAV.
  ///
  /// Returns `null` if no recording was in progress.
  Future<String?> stopRecording() async {
    final path = await _recorder.stop();
    _isRecording = false;
    return path;
  }

  /// Returns a stream of amplitude values for waveform visualization.
  Stream<Amplitude> get amplitudeStream =>
      _recorder.onAmplitudeChanged(const Duration(milliseconds: 100));

  // ------------------------------------------------------------------
  // Cleanup
  // ------------------------------------------------------------------

  /// Releases the underlying recorder.
  Future<void> dispose() async {
    if (_isRecording) {
      await _recorder.stop();
      _isRecording = false;
    }
    await _recorder.dispose();
  }
}
