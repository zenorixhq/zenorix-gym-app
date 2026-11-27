import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/features/workout/models/exercise_progression.dart';
import 'package:flutter/material.dart';

class ProgressiveOverloadBadge extends StatelessWidget {
  final ExerciseProgression progression;
  final bool compact;
  final VoidCallback? onTap;

  const ProgressiveOverloadBadge({
    super.key,
    required this.progression,
    this.compact = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // If there is no previous session baseline, do NOT display any progressive overload badge
    if (!progression.hasProgression) {
      return const SizedBox.shrink();
    }

    final isOverload = progression.isOverload;
    final isRegression = progression.isRegression;

    Color bg;
    Color border;
    Color text;
    IconData icon;

    if (isOverload) {
      bg = const Color(0xFFECFDF5);
      border = const Color(0xFFA7F3D0);
      text = const Color(0xFF059669);
      icon = Icons.trending_up_rounded;
    } else if (isRegression) {
      bg = const Color(0xFFFEF2F2);
      border = const Color(0xFFFECACA);
      text = const Color(0xFFDC2626);
      icon = Icons.trending_down_rounded;
    } else {
      bg = const Color(0xFFF1F5F9);
      border = const Color(0xFFE2E8F0);
      text = const Color(0xFF64748B);
      icon = Icons.drag_handle_rounded;
    }

    final label = compact ? progression.deltaBadgeText : progression.fullDeltaLabel;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.full),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 8 : 10,
            vertical: compact ? 3 : 4,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppRadii.full),
            border: Border.all(color: border, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: compact ? 12 : 14, color: text),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: compact ? 11 : 12,
                  fontWeight: FontWeight.w700,
                  color: text,
                  fontFamily: 'ClashDisplay',
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
