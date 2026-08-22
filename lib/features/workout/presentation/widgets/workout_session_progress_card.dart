import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';

class WorkoutSessionProgressCard extends StatelessWidget {
  final int total;
  final int current;

  const WorkoutSessionProgressCard({
    super.key,
    required this.total,
    required this.current,
  });

  @override
  Widget build(BuildContext context) {
    final double progress = current / total;
    final double percentage = progress * 100;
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
                "Exercise $current of $total",
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  fontFamily: 'ClashDisplay',
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                "${percentage.toStringAsFixed(0)}%",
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
