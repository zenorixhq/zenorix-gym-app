import 'package:camera/camera.dart';

class CameraService {
  CameraController? _controller;

  CameraController? get controller => _controller;

  bool get isInitialized =>
      _controller != null && _controller!.value.isInitialized;

  Future<void> initialize() async {
    // Always clean up the previous controller
    // before creating another one.
    await dispose();

    final cameras = await availableCameras();

    if (cameras.isEmpty) {
      throw CameraException('NoCamera', 'No camera was found on this device.');
    }

    final backCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );

    final controller = CameraController(
      backCamera,
      ResolutionPreset.high,
      enableAudio: false,
    );

    _controller = controller;

    await controller.initialize();
  }

  Future<XFile> takePicture() async {
    final controller = _controller;

    if (controller == null || !controller.value.isInitialized) {
      throw CameraException(
        'CameraNotInitialized',
        'Camera is not initialized.',
      );
    }

    return controller.takePicture();
  }

  Future<void> dispose() async {
    final controller = _controller;

    _controller = null;

    if (controller != null) {
      await controller.dispose();
    }
  }
}
