import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/features/workout/services/training_frequency_service.dart';
import 'package:flutter/material.dart';

class DynamicMuscleDiagram extends StatefulWidget {
  final List<MuscleFrequency> muscleSplits;
  final double height;
  final String? selectedMuscle;
  final ValueChanged<String?>? onMuscleSelected;

  const DynamicMuscleDiagram({
    super.key,
    required this.muscleSplits,
    this.height = 270,
    this.selectedMuscle,
    this.onMuscleSelected,
  });

  @override
  State<DynamicMuscleDiagram> createState() => _DynamicMuscleDiagramState();
}

class _DynamicMuscleDiagramState extends State<DynamicMuscleDiagram>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  String? _activeHoverMuscle;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.85, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  MuscleFrequency? _getMuscle(String name) {
    try {
      return widget.muscleSplits.firstWhere(
        (m) => m.muscleName.toLowerCase() == name.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  Color _getMuscleColor(String name) {
    final m = _getMuscle(name);
    return m?.intensityColor ?? const Color(0xFFEAB308);
  }

  String _getMuscleIntensity(String name) {
    final m = _getMuscle(name);
    return m?.intensity ?? 'LIGHT';
  }

  int _getMuscleSessions(String name) {
    final m = _getMuscle(name);
    return m?.sessionCount ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    // 312 / 285 = 1.0947 aspect ratio of humen_muscles.png
    const double imageAspectRatio = 312.0 / 285.0;
    final displayWidth = widget.height * imageAspectRatio;

    final currentSelected = widget.selectedMuscle ?? _activeHoverMuscle;

    return Center(
      child: SizedBox(
        width: displayWidth,
        height: widget.height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Base Layer: Natural Anatomical Body Diagram (Preserves original diagram colors without converting to black)
            Image.asset(
              'assets/images/workout/humen_muscles.png',
              fit: BoxFit.contain,
            ),

            // 2. Dynamic Heatmap Layer: Colors anatomical regions matching chip intensity colors
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, _) {
                return CustomPaint(
                  painter: _MuscleHeatmapPainter(
                    muscleSplits: widget.muscleSplits,
                    selectedMuscle: currentSelected,
                    pulseFactor: _pulseAnimation.value,
                  ),
                );
              },
            ),

            // 3. Interactive Hotspot Touch Targets
            _buildInteractiveHotspots(displayWidth, widget.height),

            // 4. Floating active muscle callout badge if tapped/hovered
            if (currentSelected != null)
              Positioned(
                top: 8,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(AppRadii.full),
                      boxShadow: [
                        BoxShadow(
                          color: _getMuscleColor(currentSelected)
                              .withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _getMuscleColor(currentSelected),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '$currentSelected: ${_getMuscleSessions(currentSelected)}x • ${_getMuscleIntensity(currentSelected)}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInteractiveHotspots(double width, double height) {
    // Map of muscle targets with normalized (x, y) coordinates
    final targets = <String, List<Offset>>{
      'Chest': [const Offset(0.25, 0.24)],
      'Shoulders': [
        const Offset(0.16, 0.22),
        const Offset(0.34, 0.22),
        const Offset(0.66, 0.22),
        const Offset(0.84, 0.22),
      ],
      'Back': [const Offset(0.75, 0.25)],
      'Arms': [
        const Offset(0.12, 0.35),
        const Offset(0.38, 0.35),
        const Offset(0.62, 0.35),
        const Offset(0.88, 0.35),
      ],
      'Core': [const Offset(0.25, 0.38)],
      'Legs': [
        const Offset(0.205, 0.58), // Front Left Upper Quad
        const Offset(0.285, 0.58), // Front Right Upper Quad
        const Offset(0.205, 0.68), // Front Left Lower Quad
        const Offset(0.285, 0.68), // Front Right Lower Quad
        const Offset(0.190, 0.81), // Front Left Calf
        const Offset(0.300, 0.81), // Front Right Calf
        const Offset(0.710, 0.51), // Back Left Glute
        const Offset(0.780, 0.51), // Back Right Glute
        const Offset(0.712, 0.63), // Back Left Hamstring
        const Offset(0.778, 0.63), // Back Right Hamstring
        const Offset(0.705, 0.81), // Back Left Calf
        const Offset(0.785, 0.81), // Back Right Calf
      ],
    };

    return Stack(
      children: targets.entries.expand((entry) {
        final muscleName = entry.key;
        final points = entry.value;

        return points.map((p) {
          final posX = p.dx * width - 18;
          final posY = p.dy * height - 18;

          return Positioned(
            left: posX,
            top: posY,
            width: 36,
            height: 36,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                final newSelection =
                    widget.selectedMuscle == muscleName ? null : muscleName;
                widget.onMuscleSelected?.call(newSelection);
                setState(() {
                  _activeHoverMuscle = newSelection;
                });
              },
              child: const SizedBox.expand(),
            ),
          );
        });
      }).toList(),
    );
  }
}

class _MuscleHeatmapPainter extends CustomPainter {
  final List<MuscleFrequency> muscleSplits;
  final String? selectedMuscle;
  final double pulseFactor;

  _MuscleHeatmapPainter({
    required this.muscleSplits,
    this.selectedMuscle,
    required this.pulseFactor,
  });

  MuscleFrequency? _find(String name) {
    try {
      return muscleSplits.firstWhere(
        (m) => m.muscleName.toLowerCase() == name.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Helper to paint a soft heat glow oval
    void drawHeatZone({
      required Offset center,
      required double radiusX,
      required double radiusY,
      required Color color,
      required String intensity,
      bool isSelected = false,
    }) {
      double baseOpacity;
      if (intensity == 'HEAVY' || intensity == 'HIGH') {
        baseOpacity = 0.85;
      } else if (intensity == 'MEDIUM') {
        baseOpacity = 0.72;
      } else {
        baseOpacity = 0.60;
      }

      if (isSelected) {
        baseOpacity = (baseOpacity * 1.2).clamp(0.0, 0.98);
      }

      final dynamicRadiusX = radiusX * (isSelected ? pulseFactor : 1.0);
      final dynamicRadiusY = radiusY * (isSelected ? pulseFactor : 1.0);

      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: baseOpacity),
            color.withValues(alpha: baseOpacity * 0.78),
            color.withValues(alpha: 0.12),
          ],
          stops: const [0.0, 0.72, 1.0],
        ).createShader(
          Rect.fromCenter(
            center: center,
            width: dynamicRadiusX * 2,
            height: dynamicRadiusY * 2,
          ),
        )
        ..blendMode = BlendMode.srcOver;

      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: dynamicRadiusX * 2,
          height: dynamicRadiusY * 2,
        ),
        paint,
      );

      // Core glow for saturated, unmistakable muscle tone
      final corePaint = Paint()
        ..color = color.withValues(
          alpha: isSelected ? 0.60 : (intensity == 'HEAVY' ? 0.48 : 0.35),
        )
        ..blendMode = BlendMode.srcOver;
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: dynamicRadiusX * 0.72,
          height: dynamicRadiusY * 0.72,
        ),
        corePaint,
      );
    }

    // 1. CHEST (Front Body center-chest)
    final chest = _find('Chest');
    if (chest != null) {
      drawHeatZone(
        center: Offset(w * 0.25, h * 0.24),
        radiusX: w * 0.075,
        radiusY: h * 0.048,
        color: chest.intensityColor,
        intensity: chest.intensity,
        isSelected: selectedMuscle?.toLowerCase() == 'chest',
      );
    }

    // 2. SHOULDERS (Front & Back Deltoids)
    final shoulders = _find('Shoulders');
    if (shoulders != null) {
      final isSel = selectedMuscle?.toLowerCase() == 'shoulders';
      // Front Left & Right Delts
      drawHeatZone(
        center: Offset(w * 0.165, h * 0.215),
        radiusX: w * 0.034,
        radiusY: h * 0.038,
        color: shoulders.intensityColor,
        intensity: shoulders.intensity,
        isSelected: isSel,
      );
      drawHeatZone(
        center: Offset(w * 0.335, h * 0.215),
        radiusX: w * 0.034,
        radiusY: h * 0.038,
        color: shoulders.intensityColor,
        intensity: shoulders.intensity,
        isSelected: isSel,
      );
      // Rear Delts (Back Body)
      drawHeatZone(
        center: Offset(w * 0.665, h * 0.215),
        radiusX: w * 0.034,
        radiusY: h * 0.038,
        color: shoulders.intensityColor,
        intensity: shoulders.intensity,
        isSelected: isSel,
      );
      drawHeatZone(
        center: Offset(w * 0.835, h * 0.215),
        radiusX: w * 0.034,
        radiusY: h * 0.038,
        color: shoulders.intensityColor,
        intensity: shoulders.intensity,
        isSelected: isSel,
      );
    }

    // 3. BACK (Back Body Trapezius & Latissimus Dorsi)
    final back = _find('Back');
    if (back != null) {
      final isSel = selectedMuscle?.toLowerCase() == 'back';
      drawHeatZone(
        center: Offset(w * 0.75, h * 0.25),
        radiusX: w * 0.078,
        radiusY: h * 0.065,
        color: back.intensityColor,
        intensity: back.intensity,
        isSelected: isSel,
      );
    }

    // 4. ARMS (Front Biceps & Back Triceps/Forearms)
    final arms = _find('Arms');
    if (arms != null) {
      final isSel = selectedMuscle?.toLowerCase() == 'arms';
      // Front Arms
      drawHeatZone(
        center: Offset(w * 0.125, h * 0.34),
        radiusX: w * 0.028,
        radiusY: h * 0.055,
        color: arms.intensityColor,
        intensity: arms.intensity,
        isSelected: isSel,
      );
      drawHeatZone(
        center: Offset(w * 0.375, h * 0.34),
        radiusX: w * 0.028,
        radiusY: h * 0.055,
        color: arms.intensityColor,
        intensity: arms.intensity,
        isSelected: isSel,
      );
      // Back Arms (Triceps)
      drawHeatZone(
        center: Offset(w * 0.625, h * 0.34),
        radiusX: w * 0.028,
        radiusY: h * 0.055,
        color: arms.intensityColor,
        intensity: arms.intensity,
        isSelected: isSel,
      );
      drawHeatZone(
        center: Offset(w * 0.875, h * 0.34),
        radiusX: w * 0.028,
        radiusY: h * 0.055,
        color: arms.intensityColor,
        intensity: arms.intensity,
        isSelected: isSel,
      );
    }

    // 5. CORE (Front Midsection / Abs)
    final core = _find('Core');
    if (core != null) {
      final isSel = selectedMuscle?.toLowerCase() == 'core';
      drawHeatZone(
        center: Offset(w * 0.25, h * 0.375),
        radiusX: w * 0.046,
        radiusY: h * 0.062,
        color: core.intensityColor,
        intensity: core.intensity,
        isSelected: isSel,
      );
    }

    // 6. LEGS (Front Quadriceps, Knees, Calves & Back Glutes, Hamstrings, Calves)
    final legs = _find('Legs');
    if (legs != null) {
      final isSel = selectedMuscle?.toLowerCase() == 'legs';

      // --- FRONT VIEW (Left Figure) ---
      // Front Upper Quads
      drawHeatZone(
        center: Offset(w * 0.205, h * 0.58),
        radiusX: w * 0.052,
        radiusY: h * 0.105,
        color: legs.intensityColor,
        intensity: legs.intensity,
        isSelected: isSel,
      );
      drawHeatZone(
        center: Offset(w * 0.285, h * 0.58),
        radiusX: w * 0.052,
        radiusY: h * 0.105,
        color: legs.intensityColor,
        intensity: legs.intensity,
        isSelected: isSel,
      );
      // Front Lower Quads & Tear-drops
      drawHeatZone(
        center: Offset(w * 0.205, h * 0.68),
        radiusX: w * 0.044,
        radiusY: h * 0.055,
        color: legs.intensityColor,
        intensity: legs.intensity,
        isSelected: isSel,
      );
      drawHeatZone(
        center: Offset(w * 0.285, h * 0.68),
        radiusX: w * 0.044,
        radiusY: h * 0.055,
        color: legs.intensityColor,
        intensity: legs.intensity,
        isSelected: isSel,
      );
      // Front Shins & Calves
      drawHeatZone(
        center: Offset(w * 0.190, h * 0.81),
        radiusX: w * 0.038,
        radiusY: h * 0.088,
        color: legs.intensityColor,
        intensity: legs.intensity,
        isSelected: isSel,
      );
      drawHeatZone(
        center: Offset(w * 0.300, h * 0.81),
        radiusX: w * 0.038,
        radiusY: h * 0.088,
        color: legs.intensityColor,
        intensity: legs.intensity,
        isSelected: isSel,
      );

      // --- BACK VIEW (Right Figure) ---
      // Back Glutes (Pelvis / Buttocks)
      drawHeatZone(
        center: Offset(w * 0.710, h * 0.51),
        radiusX: w * 0.055,
        radiusY: h * 0.058,
        color: legs.intensityColor,
        intensity: legs.intensity,
        isSelected: isSel,
      );
      drawHeatZone(
        center: Offset(w * 0.780, h * 0.51),
        radiusX: w * 0.055,
        radiusY: h * 0.058,
        color: legs.intensityColor,
        intensity: legs.intensity,
        isSelected: isSel,
      );
      // Back Hamstrings
      drawHeatZone(
        center: Offset(w * 0.712, h * 0.63),
        radiusX: w * 0.048,
        radiusY: h * 0.098,
        color: legs.intensityColor,
        intensity: legs.intensity,
        isSelected: isSel,
      );
      drawHeatZone(
        center: Offset(w * 0.778, h * 0.63),
        radiusX: w * 0.048,
        radiusY: h * 0.098,
        color: legs.intensityColor,
        intensity: legs.intensity,
        isSelected: isSel,
      );
      // Back Calves (Gastrocnemius & Soleus)
      drawHeatZone(
        center: Offset(w * 0.705, h * 0.81),
        radiusX: w * 0.042,
        radiusY: h * 0.090,
        color: legs.intensityColor,
        intensity: legs.intensity,
        isSelected: isSel,
      );
      drawHeatZone(
        center: Offset(w * 0.785, h * 0.81),
        radiusX: w * 0.042,
        radiusY: h * 0.090,
        color: legs.intensityColor,
        intensity: legs.intensity,
        isSelected: isSel,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MuscleHeatmapPainter oldDelegate) {
    return oldDelegate.muscleSplits != muscleSplits ||
        oldDelegate.selectedMuscle != selectedMuscle ||
        oldDelegate.pulseFactor != pulseFactor;
  }
}
