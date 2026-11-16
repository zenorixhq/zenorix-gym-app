import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';

class LeaveWorkoutProgress extends StatelessWidget {
  final int total;
  final int current;
  final String? exerciseText;

  const LeaveWorkoutProgress({
    super.key,
    required this.total,
    required this.current,
    this.exerciseText,
  });

  @override
  Widget build(BuildContext context) {
    final progress = current / total;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F6),
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PROGRESS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF4C444F),
            ),
          ),

          const SizedBox(height: AppSpacing.xs),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                exerciseText ?? 'Exercise $current of $total',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'ClashDisplay',
                  color: Color(0xFF191C1E),
                ),
              ),
              Text(
                '${(progress * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'ClashDisplay',
                  color: Color(0xFF8A56AC),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.smd),

          LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            borderRadius: BorderRadius.circular(AppRadii.full),
            backgroundColor: const Color(0xFFE1E2E4),
            valueColor: const AlwaysStoppedAnimation(Color(0xFF8A56AC)),
          ),
        ],
      ),
    );
  }
}
