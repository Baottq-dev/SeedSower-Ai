import 'dart:io';
import 'package:camera/camera.dart';

/// Wraps the `camera` package to provide a single-shot capture flow.
///
/// Lifecycle:
///   1. [initialize] — sets up the first back camera.
///   2. [capture] — takes a photo and returns the [File].
///   3. [dispose] — releases the camera resource.
class CameraService {
  CameraController? _controller;

  CameraController? get controller => _controller;

  bool get isInitialized => _controller?.value.isInitialized ?? false;

  /// Initialize the first back-facing camera.
  Future<void> initialize() async {
    final cameras = await availableCameras();
    final back = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );

    _controller = CameraController(
      back,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    await _controller!.initialize();
  }

  /// Capture a still image and return the file path.
  Future<File> capture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      throw StateError('Camera not initialized');
    }

    final xFile = await controller.takePicture();
    return File(xFile.path);
  }

  /// Release camera resources.
  Future<void> dispose() async {
    await _controller?.dispose();
    _controller = null;
  }
}
