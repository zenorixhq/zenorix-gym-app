import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';

class WorkoutSessionProgressCard extends StatelessWidget {
  final int total;
  final int current;
  final int? completedSets;
  final int? currentExercise;
  final int? totalExercises;
  final int? currentSet;
  final int? totalSetsInExercise;

  const WorkoutSessionProgressCard({
    super.key,
    required this.total,
    required this.current,
    this.completedSets,
    this.currentExercise,
    this.totalExercises,
    this.currentSet,
    this.totalSetsInExercise,
  });

  @override
  Widget build(BuildContext context) {
    final int progressNumerator = completedSets ?? current;
    final double progress =
        total > 0 ? (progressNumerator / total).clamp(0.0, 1.0) : 0.0;
    final double percentage = progress * 100;

    final String titleText = (currentExercise != null &&
            totalExercises != null &&
            currentSet != null &&
            totalSetsInExercise != null)
        ? "Ex $currentExercise/$totalExercises · Set $currentSet/$totalSetsInExercise"
        : "Exercise $current of $total";

    final String statusText =
        (currentExercise != null && totalExercises != null)
            ? (completedSets != null
                ? "$completedSets/$total done (${percentage.toStringAsFixed(0)}%)"
                : "Set $current of $total (${percentage.toStringAsFixed(0)}%)")
            : "${percentage.toStringAsFixed(0)}%";

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                titleText,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'ClashDisplay',
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                statusText,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'ClashDisplay',
                  color: Color(0xFF8B3DFF),
                ),
              ),
            ],
          ),
          LinearProgressIndicator(
            value: progress,
            minHeight: 4,
            borderRadius: BorderRadius.circular(AppRadii.full),
            backgroundColor: const Color(0x33000000),
            valueColor: const AlwaysStoppedAnimation(Color(0xFF8B3DFF)),
          ),
        ],
      ),
    );
  }
}
