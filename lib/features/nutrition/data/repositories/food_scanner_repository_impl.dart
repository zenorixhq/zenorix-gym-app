import 'package:camera/camera.dart';

import 'package:fitnessapp/features/nutrition/data/repositories/food_scanner_repository.dart';
import 'package:fitnessapp/features/nutrition/data/services/camera_service.dart';
import 'package:fitnessapp/features/nutrition/data/services/gallery_service.dart';

class FoodScannerRepositoryImpl
    implements FoodScannerRepository {
  final CameraService _cameraService;
  final GalleryService _galleryService;

  FoodScannerRepositoryImpl({
    required CameraService cameraService,
    required GalleryService galleryService,
  })  : _cameraService = cameraService,
        _galleryService = galleryService;

  @override
  CameraController? get cameraController =>
      _cameraService.controller;

  @override
  Future<void> initializeCamera() {
    return _cameraService.initialize();
  }

  @override
  Future<XFile> captureImage() {
    return _cameraService.takePicture();
  }

  @override
  Future<XFile?> pickGalleryImage() {
    return _galleryService.pickImage();
  }

  @override
  Future<void> disposeCamera() {
    return _cameraService.dispose();
  }
}