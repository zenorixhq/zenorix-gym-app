import 'package:camera/camera.dart';

abstract class FoodScannerRepository {
  CameraController? get cameraController;

  Future<void> initializeCamera();

  Future<XFile> captureImage();

  Future<XFile?> pickGalleryImage();

  Future<void> disposeCamera();
}
