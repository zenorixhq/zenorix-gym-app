import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import 'package:fitnessapp/features/nutrition/data/repositories/food_scanner_repository.dart';
import 'package:fitnessapp/features/nutrition/models/scanner_source.dart';

class FoodScannerViewModel
    extends ChangeNotifier {
  final FoodScannerRepository _repository;

  FoodScannerViewModel({
    required FoodScannerRepository repository,
  }) : _repository = repository;

  ScannerSource _selectedSource =
      ScannerSource.camera;

  bool _isInitializing = true;
  bool _isTakingPicture = false;

  String? _cameraError;

  ScannerSource get selectedSource =>
      _selectedSource;

  bool get isInitializing =>
      _isInitializing;

  bool get isTakingPicture =>
      _isTakingPicture;

  String? get cameraError =>
      _cameraError;

  CameraController? get cameraController =>
      _repository.cameraController;

  Future<void> initialize() async {
    if (_selectedSource !=
        ScannerSource.camera) {
      return;
    }

    _isInitializing = true;
    _cameraError = null;

    notifyListeners();

    try {
      await _repository.initializeCamera();

      _isInitializing = false;

      notifyListeners();
    } on CameraException catch (error) {
      _isInitializing = false;

      _cameraError =
          _getCameraErrorMessage(error);

      notifyListeners();
    } catch (error) {
      debugPrint(
        'Camera initialization error: $error',
      );

      _isInitializing = false;

      _cameraError =
          'Unable to access the camera.';

      notifyListeners();
    }
  }

  Future<void> selectSource(
    ScannerSource source,
  ) async {
    if (source == _selectedSource) {
      return;
    }

    final previousSource =
        _selectedSource;

    _selectedSource = source;
    _cameraError = null;

    notifyListeners();

    // Leaving normal camera.
    if (previousSource ==
        ScannerSource.camera) {
      await _repository.disposeCamera();
    }

    // Entering normal camera.
    if (source == ScannerSource.camera) {
      await initialize();
    }
  }

  Future<XFile?> takePicture() async {
    if (_isTakingPicture ||
        _selectedSource !=
            ScannerSource.camera) {
      return null;
    }

    _isTakingPicture = true;
    _cameraError = null;

    notifyListeners();

    try {
      return await _repository.captureImage();
    } on CameraException catch (error) {
      _cameraError =
          _getCameraErrorMessage(error);

      return null;
    } catch (error) {
      debugPrint(
        'Capture error: $error',
      );

      _cameraError =
          'Unable to capture the image.';

      return null;
    } finally {
      _isTakingPicture = false;

      notifyListeners();
    }
  }

  Future<XFile?> pickGalleryImage() async {
    try {
      return await _repository.pickGalleryImage();
    } catch (error) {
      debugPrint(
        'Gallery error: $error',
      );

      return null;
    }
  }

  Future<void> handleLifecycle(
    AppLifecycleState state,
  ) async {
    if (_selectedSource !=
        ScannerSource.camera) {
      return;
    }

    if (state ==
        AppLifecycleState.resumed) {
      await initialize();
    }
  }

  String _getCameraErrorMessage(
    CameraException error,
  ) {
    switch (error.code) {
      case 'CameraAccessDenied':
      case 'CameraAccessDeniedWithoutPrompt':
        return 'Camera permission was denied. Please allow camera access in Settings.';

      case 'CameraAccessRestricted':
        return 'Camera access is restricted on this device.';

      case 'NoCamera':
        return 'No camera was found on this device.';

      case 'CameraNotInitialized':
        return 'Camera is not initialized.';

      default:
        return 'Unable to access the camera.';
    }
  }

  @override
  void dispose() {
    unawaited(
      _repository.disposeCamera(),
    );

    super.dispose();
  }
}