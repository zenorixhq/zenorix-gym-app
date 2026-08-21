import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:flutter/material.dart';

class NutritionStatItem extends StatelessWidget {
  final Widget icon;
  final String title;
  final String value;
  final String unit;

  const NutritionStatItem({
    super.key,
    required this.icon,

    required this.title,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              const SizedBox(width: AppSpacing.xs),

              Text(
                title,
                style: AppTypography.bodySmall,
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,

            children: [
              Text(
                value,
                style: AppTypography.displayValue,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                unit,
                style: AppTypography.unitLabel,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
