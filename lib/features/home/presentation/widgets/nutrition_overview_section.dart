import 'package:fitnessapp/core/theme/app_text_styles.dart';
import 'package:fitnessapp/features/home/presentation/widgets/nutrition/nutrition_stat_card.dart';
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
        Text('NUTRITION OVERVIEW', style: AppTextStyles.sectionLabel),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: onNavigateToNutrition,
          child: NutritionStatCard(),
        ),
      ],
    );
  }
}
