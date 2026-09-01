import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'package:fitnessapp/features/nutrition/data/repositories/food_scanner_repository.dart';
import 'package:fitnessapp/features/nutrition/data/repositories/food_scanner_repository_impl.dart';
import 'package:fitnessapp/features/nutrition/data/services/barcode_service.dart';
import 'package:fitnessapp/features/nutrition/data/services/camera_service.dart';
import 'package:fitnessapp/features/nutrition/data/services/gallery_service.dart';
import 'package:fitnessapp/features/nutrition/presentation/viewmodels/food_scanner_viewmodel.dart';

// ── Services ──────────────────────────────────────────────────────────

final cameraServiceProvider = Provider<CameraService>((ref) {
  final service = CameraService();

  ref.onDispose(() {
    unawaited(service.dispose());
  });

  return service;
});

final barcodeServiceProvider = Provider<BarcodeService>((ref) {
  return BarcodeService();
});

final galleryServiceProvider = Provider<GalleryService>((ref) {
  return GalleryService();
});

// ── Repository ────────────────────────────────────────────────────────

final foodScannerRepositoryProvider = Provider<FoodScannerRepository>((ref) {
  return FoodScannerRepositoryImpl(
    cameraService: ref.read(cameraServiceProvider),
    galleryService: ref.read(galleryServiceProvider),
  );
});

// ── ViewModel ─────────────────────────────────────────────────────────

final foodScannerViewModelProvider =
    ChangeNotifierProvider<FoodScannerViewModel>(
  (ref) {
    return FoodScannerViewModel(
      repository: ref.read(foodScannerRepositoryProvider),
    );
  },
);
