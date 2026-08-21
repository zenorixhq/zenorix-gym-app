import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/shared/widgets/nutrition/nutrition_stat_card.dart';
import 'package:flutter/material.dart';

class NutritionOverviewSection extends StatelessWidget {
  final VoidCallback onNavigateToNutrition;

  const NutritionOverviewSection({
    super.key,
    required this.onNavigateToNutrition,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('NUTRITION OVERVIEW', style: AppTypography.sectionLabel),
        const SizedBox(height: AppSpacing.md),
        GestureDetector(
          onTap: onNavigateToNutrition,
          child: NutritionStatCard(),
        ),
      ],
    );
  }
}
