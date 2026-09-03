import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/nutrition/models/scanner_source.dart';
import 'package:fitnessapp/features/nutrition/presentation/viewmodels/food_scanner_providers.dart';
import 'package:fitnessapp/features/nutrition/presentation/viewmodels/food_scanner_viewmodel.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/barcode_scanner_view.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/camera_scanner_view.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/scanner_capture_button.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/scanner_overlay.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/scanner_source_selector.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/food_result_bottom_sheet.dart';

class FoodScannerScreen extends ConsumerStatefulWidget {
  const FoodScannerScreen({super.key});

  @override
  ConsumerState<FoodScannerScreen> createState() => _FoodScannerScreenState();
}

class _FoodScannerScreenState extends ConsumerState<FoodScannerScreen>
    with WidgetsBindingObserver {
  bool _isShowingBarcodeResult = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    Future.microtask(() {
      ref.read(foodScannerViewModelProvider.notifier).initialize();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    ref.read(foodScannerViewModelProvider.notifier).handleLifecycle(state);
  }

  Future<void> _takePicture() async {
    final image = await ref
        .read(foodScannerViewModelProvider.notifier)
        .takePicture();

    if (!mounted || image == null) {
      return;
    }

    debugPrint('Captured image: ${image.path}');

    await _showFoodResultSheet();
  }

  Future<void> _onBarcodeDetected(String barcode) async {
    if (_isShowingBarcodeResult || !mounted) {
      return;
    }

    _isShowingBarcodeResult = true;

    try {
      debugPrint('Barcode detected: $barcode');

      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.black.withValues(alpha: 0.45),
        enableDrag: true,
        builder: (context) {
          return const FoodResultBottomSheet();
        },
      );
    } finally {
      _isShowingBarcodeResult = false;
    }
  }

  Future<void> _openGallery() async {
    final image = await ref
        .read(foodScannerViewModelProvider.notifier)
        .pickGalleryImage();

    if (!mounted || image == null) {
      return;
    }

    debugPrint('Gallery image: ${image.path}');

    await _showFoodResultSheet();

    if (!mounted) {
      return;
    }

    await ref
        .read(foodScannerViewModelProvider.notifier)
        .selectSource(ScannerSource.camera);
  }

  Future<void> _onSourceChanged(ScannerSource source) async {
    if (source == ScannerSource.gallery) {
      await _openGallery();
      return;
    }

    await ref.read(foodScannerViewModelProvider.notifier).selectSource(source);
  }

  Future<void> _showFoodResultSheet() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      enableDrag: true,
      builder: (context) {
        return FoodResultBottomSheet();
      },
    );
  }

  Widget _buildScannerContent(FoodScannerViewModel viewModel) {
    switch (viewModel.selectedSource) {
      case ScannerSource.camera:
        return CameraScannerView(
          controller: viewModel.cameraController,
          isInitializing: viewModel.isInitializing,
          errorMessage: viewModel.cameraError,
          onRetry: viewModel.initialize,
        );

      case ScannerSource.barcode:
        return BarcodeScannerView(
          service: ref.read(barcodeServiceProvider),
          onBarcodeDetected: _onBarcodeDetected,
        );

      case ScannerSource.gallery:
        return const SizedBox.shrink();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(foodScannerViewModelProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildScannerContent(viewModel),

                  const _ScannerDimOverlay(),

                  const Center(child: ScannerOverlay()),
                ],
              ),
            ),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.xxl,
                horizontal: AppSpacing.xl,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF121212),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppRadii.xl),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ScannerSourceSelector(
                    selectedSource: viewModel.selectedSource,
                    onSourceChanged: _onSourceChanged,
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  if (viewModel.selectedSource == ScannerSource.camera)
                    ScannerCaptureButton(
                      onPressed: viewModel.isTakingPicture
                          ? () {}
                          : _takePicture,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScannerDimOverlay extends StatelessWidget {
  const _ScannerDimOverlay();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(color: Colors.black.withValues(alpha: 0.35)),
    );
  }
}
