import 'dart:convert';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/inbody/models/progress_photo_record.dart';
import 'package:flutter/material.dart';

class BeforeAfterSliderWidget extends StatefulWidget {
  final ProgressPhotoRecord beforeRecord;
  final ProgressPhotoRecord afterRecord;
  final double height;

  const BeforeAfterSliderWidget({
    super.key,
    required this.beforeRecord,
    required this.afterRecord,
    this.height = 360,
  });

  @override
  State<BeforeAfterSliderWidget> createState() =>
      _BeforeAfterSliderWidgetState();
}

class _BeforeAfterSliderWidgetState extends State<BeforeAfterSliderWidget> {
  double _fraction = 0.5;

  Widget _buildImage(String source) {
    if (source.startsWith('data:image')) {
      try {
        final commaIdx = source.indexOf(',');
        final base64Str =
            commaIdx != -1 ? source.substring(commaIdx + 1) : source;
        return Image.memory(
          base64Decode(base64Str),
          fit: BoxFit.cover,
          width: double.infinity,
          height: widget.height,
        );
      } catch (_) {}
    }

    return Image.network(
      source,
      fit: BoxFit.cover,
      width: double.infinity,
      height: widget.height,
      errorBuilder: (_, _, _) => Container(
        color: const Color(0xFF1E293B),
        child: const Center(
          child: Icon(Icons.broken_image, color: Colors.white54, size: 40),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}';
  }

  @override
  Widget build(BuildContext context) {
    final before = widget.beforeRecord;
    final after = widget.afterRecord;
    final weightDelta = after.weightKg - before.weightKg;

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;

            return ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.xl),
              child: SizedBox(
                width: width,
                height: widget.height,
                child: Stack(
                  children: [
                    // 1. Background "AFTER" image
                    Positioned.fill(
                      child: _buildImage(after.imageUrl),
                    ),

                    // 2. Foreground "BEFORE" image with ClipRect
                    Positioned.fill(
                      child: ClipRect(
                        clipper: _HorizontalClipper(width * _fraction),
                        child: _buildImage(before.imageUrl),
                      ),
                    ),

                    // 3. Before Chip (Top Left)
                    Positioned(
                      top: AppSpacing.md,
                      left: AppSpacing.md,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(AppRadii.full),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Text(
                          'BEFORE · ${_formatDate(before.date)} · ${before.weightKg.toStringAsFixed(1)} kg',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'ClashDisplay',
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                    // 4. After Chip (Top Right)
                    Positioned(
                      top: AppSpacing.md,
                      right: AppSpacing.md,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFF059669).withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(AppRadii.full),
                          border: Border.all(
                            color: const Color(0xFF34D399).withValues(alpha: 0.6),
                          ),
                        ),
                        child: Text(
                          'AFTER · ${_formatDate(after.date)} · ${after.weightKg.toStringAsFixed(1)} kg',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'ClashDisplay',
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                    // 5. Vertical Divider Line
                    Positioned(
                      left: width * _fraction - 1.5,
                      top: 0,
                      bottom: 0,
                      child: Container(
                        width: 3,
                        color: Colors.white,
                      ),
                    ),

                    // 6. Interactive Drag Handle
                    Positioned(
                      left: width * _fraction - 22,
                      top: widget.height / 2 - 22,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onHorizontalDragUpdate: (details) {
                          setState(() {
                            _fraction =
                                (_fraction + details.delta.dx / width).clamp(0.05, 0.95);
                          });
                        },
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.35),
                                blurRadius: 10,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.compare_arrows_rounded,
                              size: 26,
                              color: Color(0xFF1E1B4B),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // 7. Touch overlay for smooth full-width drag gesture
                    Positioned.fill(
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onHorizontalDragUpdate: (details) {
                          setState(() {
                            _fraction =
                                (details.localPosition.dx / width).clamp(0.05, 0.95);
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 12),

        // Comparison Stats Pill Row
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(AppRadii.lg),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatItem(
                label: 'WEIGHT DELTA',
                value:
                    '${weightDelta <= 0 ? "" : "+"}${weightDelta.toStringAsFixed(1)} kg',
                isSuccess: weightDelta <= 0,
              ),
              Container(width: 1, height: 24, color: const Color(0xFFCBD5E1)),
              _StatItem(
                label: 'BODY FAT',
                value: before.bodyFatPercentage != null &&
                        after.bodyFatPercentage != null
                    ? '${(after.bodyFatPercentage! - before.bodyFatPercentage!).toStringAsFixed(1)}%'
                    : 'Tracked',
                isSuccess: true,
              ),
              Container(width: 1, height: 24, color: const Color(0xFFCBD5E1)),
              _StatItem(
                label: 'TIMEFRAME',
                value:
                    '${after.date.difference(before.date).inDays ~/ 7} Weeks',
                isSuccess: false,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final bool isSuccess;

  const _StatItem({
    required this.label,
    required this.value,
    required this.isSuccess,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            fontFamily: 'ClashDisplay',
            color: isSuccess ? const Color(0xFF059669) : const Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}

class _HorizontalClipper extends CustomClipper<Rect> {
  final double splitX;

  _HorizontalClipper(this.splitX);

  @override
  Rect getClip(Size size) {
    return Rect.fromLTRB(0, 0, splitX, size.height);
  }

  @override
  bool shouldReclip(_HorizontalClipper oldClipper) {
    return oldClipper.splitX != splitX;
  }
}
