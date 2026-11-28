import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

class ProfilePhotoCropScreen extends StatefulWidget {
  final Uint8List? imageBytes;
  final String? imageSource;
  final String title;
  final Future<void> Function(String base64Image)? onSave;

  const ProfilePhotoCropScreen({
    super.key,
    this.imageBytes,
    this.imageSource,
    this.title = 'Crop Profile Photo',
    this.onSave,
  });

  /// Static helper to launch the cropper screen and return true if saved
  static Future<bool?> open(
    BuildContext context, {
    Uint8List? imageBytes,
    String? imageSource,
    String title = 'Crop Profile Photo',
    Future<void> Function(String base64Image)? onSave,
  }) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => ProfilePhotoCropScreen(
          imageBytes: imageBytes,
          imageSource: imageSource,
          title: title,
          onSave: onSave,
        ),
      ),
    );
  }

  @override
  State<ProfilePhotoCropScreen> createState() => _ProfilePhotoCropScreenState();
}

class _ProfilePhotoCropScreenState extends State<ProfilePhotoCropScreen> {
  final GlobalKey _cropKey = GlobalKey();
  final TransformationController _transformationController =
      TransformationController();

  Uint8List? _resolvedBytes;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  int _rotationQuarterTurns = 0;
  bool _isFlipped = false;
  double _zoomSliderValue = 1.0;
  bool _showGrid = true;

  @override
  void initState() {
    super.initState();
    _transformationController.addListener(_onTransformationChanged);
    _initImageBytes();
  }

  @override
  void dispose() {
    _transformationController.removeListener(_onTransformationChanged);
    _transformationController.dispose();
    super.dispose();
  }

  void _onTransformationChanged() {
    // Keep slider in sync with multi-touch pinch gestures
    final matrix = _transformationController.value;
    final scale = matrix.getMaxScaleOnAxis();
    if ((scale - _zoomSliderValue).abs() > 0.05) {
      setState(() {
        _zoomSliderValue = scale.clamp(0.5, 4.0);
      });
    }
  }

  Future<void> _initImageBytes() async {
    if (widget.imageBytes != null && widget.imageBytes!.isNotEmpty) {
      setState(() {
        _resolvedBytes = widget.imageBytes;
        _isLoading = false;
      });
      return;
    }

    if (widget.imageSource != null && widget.imageSource!.isNotEmpty) {
      final bytes =
          await ProfileImageService.resolveImageBytes(widget.imageSource!);
      if (mounted) {
        if (bytes != null && bytes.isNotEmpty) {
          setState(() {
            _resolvedBytes = bytes;
            _isLoading = false;
          });
        } else {
          setState(() {
            _isLoading = false;
            _errorMessage = 'Could not load image. Please select another photo.';
          });
        }
      }
      return;
    }

    setState(() {
      _isLoading = false;
      _errorMessage = 'No image provided to crop.';
    });
  }

  void _onZoomSliderChanged(double newScale) {
    setState(() {
      _zoomSliderValue = newScale;
      final current = _transformationController.value.clone();
      final tx = current.storage[12];
      final ty = current.storage[13];

      _transformationController.value = Matrix4.identity()
        ..translate(tx, ty)
        ..scale(newScale);
    });
  }

  void _rotateClockwise() {
    setState(() {
      _rotationQuarterTurns = (_rotationQuarterTurns + 1) % 4;
    });
  }

  void _rotateCounterClockwise() {
    setState(() {
      _rotationQuarterTurns = (_rotationQuarterTurns + 3) % 4;
    });
  }

  void _toggleFlip() {
    setState(() {
      _isFlipped = !_isFlipped;
    });
  }

  void _toggleGrid() {
    setState(() {
      _showGrid = !_showGrid;
    });
  }

  void _resetTransform() {
    setState(() {
      _rotationQuarterTurns = 0;
      _isFlipped = false;
      _zoomSliderValue = 1.0;
      _transformationController.value = Matrix4.identity();
    });
  }

  Future<String?> _captureCroppedImage() async {
    try {
      final boundary =
          _cropKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;

      // Render at 2.0 pixel ratio for crisp 560x560 avatar that persists reliably
      final ui.Image image = await boundary.toImage(pixelRatio: 2.0);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return null;

      final pngBytes = byteData.buffer.asUint8List();
      return 'data:image/png;base64,${base64Encode(pngBytes)}';
    } catch (e) {
      debugPrint('ProfilePhotoCropScreen._captureCroppedImage error: $e');
      return null;
    }
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      final base64Image = await _captureCroppedImage();
      if (base64Image != null) {
        if (widget.onSave != null) {
          await widget.onSave!(base64Image);
        } else if (AuthService.isTrainer) {
          await ProfileImageService.setCoachAvatar(base64Image);
        } else {
          await ProfileImageService.setAvatar(base64Image);
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle, color: Color(0xFF10B981), size: 18),
                  SizedBox(width: 8),
                  Text('Profile photo updated successfully!'),
                ],
              ),
              backgroundColor: Color(0xFF0F172A),
              behavior: SnackBarBehavior.floating,
              duration: Duration(seconds: 2),
            ),
          );
          Navigator.of(context).pop(true);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to crop photo. Please try again.'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('ProfilePhotoCropScreen save error: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E1A),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white, size: 24),
          onPressed: () => Navigator.of(context).pop(false),
        ),
        title: Text(
          widget.title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            fontFamily: 'ClashDisplay',
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        actions: [
          if (!_isLoading && _errorMessage == null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: TextButton.icon(
                onPressed: _isSaving ? null : _handleSave,
                icon: _isSaving
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_rounded, size: 18, color: Colors.white),
                label: Text(
                  _isSaving ? 'Saving' : 'Apply',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    fontFamily: 'ClashDisplay',
                  ),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFF7C3AED),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.full),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF7C3AED),
                ),
              )
            : _errorMessage != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.broken_image_rounded,
                              size: 54, color: Colors.redAccent),
                          const SizedBox(height: 16),
                          Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF7C3AED),
                            ),
                            child: const Text('Go Back'),
                          ),
                        ],
                      ),
                    ),
                  )
                : Column(
                    children: [
                      // Instructions badge
                      Container(
                        margin: const EdgeInsets.only(top: 8, bottom: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(AppRadii.full),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.15),
                            width: 0.8,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.pinch_rounded,
                                size: 14, color: Color(0xFFA78BFA)),
                            SizedBox(width: 6),
                            Text(
                              'Pinch, drag or rotate to frame your avatar',
                              style: TextStyle(
                                color: Color(0xFFE2E8F0),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Viewport Area with Crop Viewfinder
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final cropSize = math.min(
                              constraints.maxWidth * 0.78,
                              math.min(constraints.maxHeight * 0.78, 300.0),
                            );

                            return Stack(
                              alignment: Alignment.center,
                              children: [
                                // Full backdrop dark tint
                                Positioned.fill(
                                  child: Container(
                                    color: const Color(0xFF0F172A),
                                  ),
                                ),

                                // Crop Circle Viewfinder (RepaintBoundary)
                                SizedBox(
                                  width: cropSize,
                                  height: cropSize,
                                  child: RepaintBoundary(
                                    key: _cropKey,
                                    child: ClipOval(
                                      child: Container(
                                        width: cropSize,
                                        height: cropSize,
                                        color: Colors.black,
                                        child: Transform(
                                          alignment: Alignment.center,
                                          transform: Matrix4.identity()
                                            ..scale(_isFlipped ? -1.0 : 1.0, 1.0)
                                            ..rotateZ(_rotationQuarterTurns *
                                                (math.pi / 2)),
                                          child: InteractiveViewer(
                                            transformationController:
                                                _transformationController,
                                            minScale: 0.5,
                                            maxScale: 5.0,
                                            boundaryMargin:
                                                EdgeInsets.all(cropSize * 1.5),
                                            panEnabled: true,
                                            scaleEnabled: true,
                                            clipBehavior: Clip.none,
                                            child: Image.memory(
                                              _resolvedBytes!,
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                // Guide Overlay (Rule-of-Thirds Grid & Border)
                                // Not inside the RepaintBoundary, so grid lines are NOT exported!
                                IgnorePointer(
                                  child: SizedBox(
                                    width: cropSize,
                                    height: cropSize,
                                    child: CustomPaint(
                                      size: Size(cropSize, cropSize),
                                      painter: _CropGuidePainter(
                                        showGrid: _showGrid,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),

                      // Bottom Toolbar & Adjustments
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 16),
                        decoration: const BoxDecoration(
                          color: Color(0xFF0F172A),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(AppRadii.xxl),
                            topRight: Radius.circular(AppRadii.xxl),
                          ),
                          border: Border(
                            top: BorderSide(
                              color: Color(0xFF1E293B),
                              width: 1,
                            ),
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Zoom Slider Row
                            Row(
                              children: [
                                const Icon(Icons.zoom_out,
                                    color: Color(0xFF94A3B8), size: 18),
                                Expanded(
                                  child: SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      activeTrackColor: const Color(0xFF7C3AED),
                                      inactiveTrackColor:
                                          const Color(0xFF334155),
                                      thumbColor: const Color(0xFF9333EA),
                                      overlayColor: const Color(0xFF7C3AED)
                                          .withValues(alpha: 0.2),
                                      trackHeight: 3.5,
                                      thumbShape: const RoundSliderThumbShape(
                                          enabledThumbRadius: 7),
                                    ),
                                    child: Slider(
                                      value: _zoomSliderValue,
                                      min: 0.5,
                                      max: 4.0,
                                      onChanged: _onZoomSliderChanged,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.zoom_in,
                                    color: Color(0xFF94A3B8), size: 18),
                              ],
                            ),

                            const SizedBox(height: 6),

                            // Toolbar Buttons: Rotate, Flip, Grid, Reset
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _CropToolButton(
                                  icon: Icons.rotate_left_rounded,
                                  label: 'Rotate L',
                                  onTap: _rotateCounterClockwise,
                                ),
                                _CropToolButton(
                                  icon: Icons.rotate_right_rounded,
                                  label: 'Rotate R',
                                  onTap: _rotateClockwise,
                                ),
                                _CropToolButton(
                                  icon: Icons.flip_rounded,
                                  label: 'Flip',
                                  isActive: _isFlipped,
                                  onTap: _toggleFlip,
                                ),
                                _CropToolButton(
                                  icon: _showGrid
                                      ? Icons.grid_on_rounded
                                      : Icons.grid_off_rounded,
                                  label: 'Grid',
                                  isActive: _showGrid,
                                  onTap: _toggleGrid,
                                ),
                                _CropToolButton(
                                  icon: Icons.restart_alt_rounded,
                                  label: 'Reset',
                                  onTap: _resetTransform,
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            // Primary Save Button
                            ProActionButton(
                              text: 'Save as Profile Photo',
                              fontSize: 15,
                              radius: AppRadii.lg,
                              isLoading: _isSaving,
                              onTap: _handleSave,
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

class _CropToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;

  const _CropToolButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isActive
                    ? const Color(0xFF7C3AED).withValues(alpha: 0.3)
                    : const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(AppRadii.md),
                border: Border.all(
                  color: isActive
                      ? const Color(0xFF7C3AED)
                      : const Color(0xFF334155),
                  width: 1,
                ),
              ),
              child: Icon(
                icon,
                size: 20,
                color: isActive ? const Color(0xFFC4B5FD) : Colors.white70,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isActive ? const Color(0xFFC4B5FD) : Colors.white60,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CropGuidePainter extends CustomPainter {
  final bool showGrid;

  _CropGuidePainter({this.showGrid = true});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    // Glowing Circular Border
    final glowPaint = Paint()
      ..color = const Color(0xFF7C3AED).withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0;
    canvas.drawOval(rect, glowPaint);

    final borderPaint = Paint()
      ..color = const Color(0xFF9333EA)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawOval(rect, borderPaint);

    if (showGrid) {
      final gridPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;

      // Vertical 1/3 and 2/3 guidelines
      final x1 = size.width / 3;
      final x2 = (size.width * 2) / 3;
      canvas.drawLine(Offset(x1, 0), Offset(x1, size.height), gridPaint);
      canvas.drawLine(Offset(x2, 0), Offset(x2, size.height), gridPaint);

      // Horizontal 1/3 and 2/3 guidelines
      final y1 = size.height / 3;
      final y2 = (size.height * 2) / 3;
      canvas.drawLine(Offset(0, y1), Offset(size.width, y1), gridPaint);
      canvas.drawLine(Offset(0, y2), Offset(size.width, y2), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CropGuidePainter oldDelegate) =>
      oldDelegate.showGrid != showGrid;
}
