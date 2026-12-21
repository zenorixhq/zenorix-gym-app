import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/nutrition/models/food_model.dart';
import 'package:fitnessapp/features/nutrition/models/scanner_source.dart';
import 'package:fitnessapp/features/nutrition/presentation/viewmodels/food_scanner_providers.dart';
import 'package:fitnessapp/features/nutrition/presentation/viewmodels/food_scanner_viewmodel.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/barcode_scanner_view.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/camera_scanner_view.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/scanner_capture_button.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/scanner_overlay.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/scanner_source_selector.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/food_result_bottom_sheet.dart';
import 'package:fitnessapp/features/nutrition/services/food_recognition_service.dart';
import 'package:fitnessapp/features/nutrition/services/open_food_facts_service.dart';
import 'package:go_router/go_router.dart';

class FoodScannerScreen extends ConsumerStatefulWidget {
  const FoodScannerScreen({super.key});

  @override
  ConsumerState<FoodScannerScreen> createState() => _FoodScannerScreenState();
}

class _FoodScannerScreenState extends ConsumerState<FoodScannerScreen>
    with WidgetsBindingObserver {
  bool _isShowingBarcodeResult = false;
  bool _isLookingUpBarcode = false;
  bool _isAnalyzingPhoto = false;
  Uint8List? _capturedPreviewBytes;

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
    if (_isAnalyzingPhoto) return;

    final image = await ref
        .read(foodScannerViewModelProvider.notifier)
        .takePicture();

    if (!mounted || image == null) {
      return;
    }

    await _analyzeFoodImage(image);
  }

  Future<void> _onBarcodeDetected(String barcode) async {
    if (_isShowingBarcodeResult || !mounted) {
      return;
    }

    setState(() {
      _isShowingBarcodeResult = true;
      _isLookingUpBarcode = true;
    });

    try {
      debugPrint('Barcode detected: $barcode');

      final FoodModel? food =
          await OpenFoodFactsService.fetchProductByBarcode(barcode);

      if (!mounted) return;
      setState(() => _isLookingUpBarcode = false);

      if (food != null) {
        await showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          barrierColor: Colors.black.withValues(alpha: 0.45),
          enableDrag: true,
          builder: (context) {
            return FoodResultBottomSheet(food: food);
          },
        );
      } else {
        await _showCustomBarcodeFoodDialog(barcode);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLookingUpBarcode = false;
          _isShowingBarcodeResult = false;
        });
      }
    }
  }

  Future<void> _showCustomBarcodeFoodDialog(String barcode) async {
    final nameCtrl = TextEditingController();
    final calCtrl = TextEditingController();
    final protCtrl = TextEditingController(text: '0');
    final carbCtrl = TextEditingController(text: '0');
    final fatCtrl = TextEditingController(text: '0');

    final created = await showDialog<FoodModel>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xl),
        ),
        title: const Text(
          'Product Not Found — Add Custom',
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontFamily: 'ClashDisplay',
            fontWeight: FontWeight.w600,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Barcode $barcode wasn\'t in Open Food Facts. Save it once for instant future scans:',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 12),
              _darkField(nameCtrl, 'Food name (e.g. Protein Bar)'),
              const SizedBox(height: 8),
              _darkField(calCtrl, 'Calories (kcal)', numeric: true),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _darkField(protCtrl, 'Protein (g)', numeric: true),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _darkField(carbCtrl, 'Carbs (g)', numeric: true),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _darkField(fatCtrl, 'Fat (g)', numeric: true),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF9132DB),
            ),
            onPressed: () {
              final name = nameCtrl.text.trim();
              final cal = double.tryParse(calCtrl.text.trim()) ?? 0;
              if (name.isEmpty) return;
              Navigator.pop(
                dialogCtx,
                FoodModel(
                  id: barcode,
                  name: name,
                  servingSize: 100,
                  servingUnit: 'g',
                  calories: cal,
                  protein: double.tryParse(protCtrl.text.trim()) ?? 0,
                  carbs: double.tryParse(carbCtrl.text.trim()) ?? 0,
                  fat: double.tryParse(fatCtrl.text.trim()) ?? 0,
                ),
              );
            },
            child: const Text('Save & Log', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    nameCtrl.dispose();
    calCtrl.dispose();
    protCtrl.dispose();
    carbCtrl.dispose();
    fatCtrl.dispose();

    if (created != null && mounted) {
      await OpenFoodFactsService.saveCustomBarcodeFood(barcode, created);
      if (!mounted) return;
      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.black.withValues(alpha: 0.45),
        enableDrag: true,
        builder: (_) => FoodResultBottomSheet(food: created),
      );
    }
  }

  Widget _darkField(
    TextEditingController ctrl,
    String hint, {
    bool numeric = false,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: numeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      style: const TextStyle(color: Colors.white, fontSize: 13),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38, fontSize: 12),
        isDense: true,
        filled: true,
        fillColor: Colors.black26,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: const BorderSide(color: Colors.white24),
        ),
      ),
    );
  }

  Future<void> _showManualBarcodeDialog() async {
    final textController = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xl),
        ),
        title: const Text(
          'Enter or Test Barcode',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontFamily: "ClashDisplay",
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Type any product barcode or tap a sample to test real lookup in Open Food Facts:',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: textController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'e.g. 3017620422003',
                hintStyle: const TextStyle(color: Colors.white38),
                filled: true,
                fillColor: Colors.black26,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  borderSide: const BorderSide(color: Colors.white24),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'QUICK SAMPLES (Tap to test):',
              style: TextStyle(
                color: Color(0xFFC084FC),
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _sampleChip(dialogCtx, 'Nutella', '3017620422003'),
                _sampleChip(dialogCtx, 'Coca-Cola', '5449000000996'),
                _sampleChip(dialogCtx, 'Oreo', '7622210449283'),
                _sampleChip(dialogCtx, "Lay's", '028400040044'),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF9132DB),
            ),
            onPressed: () {
              final barcode = textController.text.trim();
              if (barcode.isNotEmpty) {
                Navigator.pop(dialogCtx);
                _onBarcodeDetected(barcode);
              }
            },
            child: const Text(
              'Look Up',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sampleChip(BuildContext dialogCtx, String label, String barcode) {
    return ActionChip(
      backgroundColor: const Color(0xFF334155),
      label: Text(label, style: const TextStyle(color: Colors.white, fontSize: 11)),
      onPressed: () {
        Navigator.pop(dialogCtx);
        _onBarcodeDetected(barcode);
      },
    );
  }

  Future<void> _openGallery() async {
    if (_isAnalyzingPhoto) return;

    final image = await ref
        .read(foodScannerViewModelProvider.notifier)
        .pickGalleryImage();

    if (!mounted || image == null) {
      return;
    }

    await _analyzeFoodImage(image);

    if (!mounted) {
      return;
    }

    await ref
        .read(foodScannerViewModelProvider.notifier)
        .selectSource(ScannerSource.camera);
  }

  Future<void> _analyzeFoodImage(XFile image) async {
    Uint8List? bytes;
    try {
      bytes = await image.readAsBytes();
    } catch (_) {
      if (!mounted) return;
      await _showRecognitionErrorDialog('Could not read the selected photo.');
      return;
    }

    if (!mounted) return;
    setState(() {
      _isAnalyzingPhoto = true;
      _capturedPreviewBytes = bytes;
    });

    try {
      final result = await FoodRecognitionService.recognizeBytes(
        bytes,
        mimeType: FoodRecognitionService.inferMimeType(image),
      );

      if (!mounted) return;
      setState(() {
        _isAnalyzingPhoto = false;
        _capturedPreviewBytes = null;
      });

      if (!result.isFood) {
        await _showRecognitionErrorDialog(
          "Couldn't clearly identify food in this photo. Try a closer, well-lit shot or enter the meal manually.",
          title: 'No Food Detected',
        );
        return;
      }

      await _showFoodResultSheet(
        food: result.toCombinedFoodModel(),
        previewBytes: bytes,
        confidence: result.confidence,
        aiNotes: result.notes,
        recognizedItems: result.toFoodModels(),
      );
    } on FoodRecognitionException catch (e) {
      if (!mounted) return;
      setState(() {
        _isAnalyzingPhoto = false;
        _capturedPreviewBytes = null;
      });
      await _showRecognitionErrorDialog(e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isAnalyzingPhoto = false;
        _capturedPreviewBytes = null;
      });
      await _showRecognitionErrorDialog(
        'Something went wrong while analyzing your photo. Please try again.',
      );
    }
  }

  Future<void> _showRecognitionErrorDialog(
    String message, {
    String title = 'Could Not Analyze Photo',
  }) async {
    await showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xl),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontFamily: 'ClashDisplay',
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              if (mounted) {
                context.push(AppRoutes.addFood);
              }
            },
            child: const Text(
              'Enter Manually',
              style: TextStyle(color: Color(0xFFC084FC)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF9132DB),
            ),
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Retake', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _onSourceChanged(ScannerSource source) async {
    if (source == ScannerSource.gallery) {
      await _openGallery();
      return;
    }

    await ref.read(foodScannerViewModelProvider.notifier).selectSource(source);
  }

  Future<void> _showFoodResultSheet({
    required FoodModel food,
    Uint8List? previewBytes,
    String? confidence,
    String? aiNotes,
    List<FoodModel>? recognizedItems,
  }) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      enableDrag: true,
      builder: (context) {
        return FoodResultBottomSheet(
          food: food,
          previewBytes: previewBytes,
          confidence: confidence,
          aiNotes: aiNotes,
          recognizedItems: recognizedItems,
        );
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
          isPaused: _isShowingBarcodeResult,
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
            // Top Controls Bar (Back & Manual Barcode)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _showManualBarcodeDialog,
                    icon: const Icon(
                      Icons.qr_code_scanner,
                      size: 16,
                      color: Color(0xFFC084FC),
                    ),
                    label: const Text(
                      'Enter Barcode',
                      style: TextStyle(
                        color: Color(0xFFC084FC),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white10,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildScannerContent(viewModel),

                  const _ScannerDimOverlay(),

                  const Center(child: ScannerOverlay()),

                  if (_isLookingUpBarcode)
                    Positioned(
                      bottom: 24,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black87,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFC084FC)),
                          ),
                          child: const Text(
                            'Looking up barcode...',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),

                  if (_isAnalyzingPhoto)
                    Container(
                      color: Colors.black.withValues(alpha: 0.78),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_capturedPreviewBytes != null) ...[
                              ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(AppRadii.xl),
                                child: Image.memory(
                                  _capturedPreviewBytes!,
                                  width: 180,
                                  height: 180,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(height: 20),
                            ],
                            const CircularProgressIndicator(
                              color: Color(0xFFC084FC),
                              strokeWidth: 3,
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Analyzing meal...',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontFamily: 'ClashDisplay',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Estimating portions & macros with AI',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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
                      onPressed: (viewModel.isTakingPicture || _isAnalyzingPhoto)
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
