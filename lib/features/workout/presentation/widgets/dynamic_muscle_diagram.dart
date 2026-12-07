import 'package:fitnessapp/features/workout/data/muscle_map_svg_paths.dart';
import 'package:fitnessapp/features/workout/services/training_frequency_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DynamicMuscleDiagram extends StatefulWidget {
  final List<MuscleFrequency> muscleSplits;
  final Map<String, GranularMuscleStatus> granularMuscles;
  final double height;
  final String? selectedMuscle;
  final ValueChanged<String?>? onMuscleSelected;

  const DynamicMuscleDiagram({
    super.key,
    required this.muscleSplits,
    this.granularMuscles = const {},
    this.height = 270,
    this.selectedMuscle,
    this.onMuscleSelected,
  });

  @override
  State<DynamicMuscleDiagram> createState() => _DynamicMuscleDiagramState();
}

class _DynamicMuscleDiagramState extends State<DynamicMuscleDiagram> {
  String? _activeMuscleId;

  String? _resolveSelectedId() {
    final sel = widget.selectedMuscle ?? _activeMuscleId;
    if (sel == null) return null;
    if (MuscleMapSvgPaths.svgGroups.containsKey(sel)) return sel;

    final lower = sel.toLowerCase();
    for (final entry in MuscleMapSvgPaths.labels.entries) {
      if (entry.value.toLowerCase() == lower) return entry.key;
    }

    // Coarse-group fallback mapping
    switch (lower) {
      case 'chest':
        return 'chest';
      case 'back':
        return 'lats';
      case 'legs':
        return 'quads';
      case 'shoulders':
        return 'front-delts';
      case 'arms':
        return 'biceps';
      case 'core':
        return 'abs';
      default:
        return null;
    }
  }

  Map<String, String> _resolveHexColors() {
    if (widget.granularMuscles.isNotEmpty) {
      return {
        for (final e in widget.granularMuscles.entries) e.key: e.value.hexColor,
      };
    }

    // Fallback: derive colors from coarse muscleSplits if granularMuscles wasn't passed
    String hexFor(String coarseName) {
      for (final m in widget.muscleSplits) {
        if (m.muscleName.toLowerCase() == coarseName.toLowerCase()) {
          final argb = m.intensityColor.toARGB32() & 0x00FFFFFF;
          return '#${argb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
        }
      }
      return MuscleMapSvgPaths.paletteHex[0];
    }

    return {
      'chest': hexFor('Chest'),
      'front-delts': hexFor('Shoulders'),
      'rear-delts': hexFor('Shoulders'),
      'traps': hexFor('Shoulders'),
      'biceps': hexFor('Arms'),
      'triceps': hexFor('Arms'),
      'forearms': hexFor('Arms'),
      'upper-back': hexFor('Back'),
      'lats': hexFor('Back'),
      'lower-back': hexFor('Back'),
      'abs': hexFor('Core'),
      'obliques': hexFor('Core'),
      'quads': hexFor('Legs'),
      'adductors': hexFor('Legs'),
      'hamstrings': hexFor('Legs'),
      'glutes': hexFor('Legs'),
      'calves': hexFor('Legs'),
      'shins': hexFor('Legs'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final activeId = _resolveSelectedId();
    final hexColors = _resolveHexColors();
    final overlaySvg = MuscleMapSvgPaths.buildOverlaySvg(
      hexColors,
      selectedMuscleId: activeId,
    );
    final activeStatus =
        activeId != null ? widget.granularMuscles[activeId] : null;

    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: Center(
        child: AspectRatio(
          aspectRatio:
              MuscleMapSvgPaths.viewBoxWidth / MuscleMapSvgPaths.viewBoxHeight,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final h = constraints.maxHeight;

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  // 1. Light-grey anatomical silhouette base (extracted from Unit45-Muscle-Map.svg)
                  Positioned.fill(
                    child: Image.asset(
                      'assets/images/workout/humen_muscles_light.png',
                      fit: BoxFit.contain,
                    ),
                  ),

                  // 2. Exact 18-group anatomical vector SVG overlay
                  Positioned.fill(
                    child: SvgPicture.string(
                      overlaySvg,
                      fit: BoxFit.contain,
                    ),
                  ),

                  // 3. Interactive tap hotspots for all 18 muscle groups
                  _buildInteractiveHotspots(w, h, activeId),

                  // 4. Floating callout badge when a muscle is selected
                  if (activeId != null)
                    Positioned(
                      bottom: 4,
                      left: 8,
                      right: 8,
                      child: IgnorePointer(
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F172A)
                                  .withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.18),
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
                                    color: activeStatus?.color ??
                                        const Color(0xFFEF4444),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    activeStatus != null
                                        ? '${activeStatus.label} • ${activeStatus.statusText}'
                                        : (MuscleMapSvgPaths.labels[activeId] ??
                                            activeId),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildInteractiveHotspots(
    double width,
    double height,
    String? activeId,
  ) {
    const targets = <String, List<Offset>>{
      'chest': [Offset(0.235, 0.23)],
      'front-delts': [Offset(0.135, 0.21), Offset(0.335, 0.21)],
      'biceps': [Offset(0.115, 0.30), Offset(0.355, 0.30)],
      'forearms': [Offset(0.085, 0.40), Offset(0.385, 0.40)],
      'abs': [Offset(0.235, 0.35)],
      'obliques': [Offset(0.175, 0.35), Offset(0.295, 0.35)],
      'quads': [Offset(0.180, 0.57), Offset(0.290, 0.57)],
      'adductors': [Offset(0.210, 0.53), Offset(0.260, 0.53)],
      'shins': [Offset(0.185, 0.78), Offset(0.285, 0.78)],
      'traps': [Offset(0.761, 0.17)],
      'rear-delts': [Offset(0.660, 0.21), Offset(0.862, 0.21)],
      'upper-back': [Offset(0.761, 0.24)],
      'triceps': [Offset(0.635, 0.30), Offset(0.887, 0.30)],
      'lats': [Offset(0.700, 0.32), Offset(0.822, 0.32)],
      'lower-back': [Offset(0.761, 0.38)],
      'glutes': [Offset(0.715, 0.49), Offset(0.807, 0.49)],
      'hamstrings': [Offset(0.715, 0.61), Offset(0.807, 0.61)],
      'calves': [Offset(0.710, 0.77), Offset(0.812, 0.77)],
    };

    return Stack(
      children: targets.entries.expand((entry) {
        final id = entry.key;
        return entry.value.map((p) {
          return Positioned(
            left: p.dx * width - 16,
            top: p.dy * height - 16,
            width: 32,
            height: 32,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                final next = activeId == id ? null : id;
                setState(() => _activeMuscleId = next);
                widget.onMuscleSelected?.call(next);
              },
              child: const SizedBox.expand(),
            ),
          );
        });
      }).toList(),
    );
  }
}
