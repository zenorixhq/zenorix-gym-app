import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class MealFoodItem extends StatelessWidget {
  final String foodName;
  final String calories;
  final String servings;
  const MealFoodItem({
    super.key,
    required this.foodName,
    required this.calories,
    required this.servings,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        context.push(AppRoutes.foddDetails);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
      
                children: [
                  Text(
                    foodName,
                    style: AppTypography.bodyMedium,
                  ),
                  SizedBox(height: AppSpacing.xs),
                  Text(
                    '$calories Cal, $servings Serving',
                    style: TextStyle(
                      fontSize: 12,
                      fontFamily: 'ClashDisplay',
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            HugeIcon(
              icon: HugeIcons.strokeRoundedArrowRight01,
              size: 24.0,
              color: AppColors.textSecondary,
              strokeWidth: 2.0,
            ),
          ],
        ),
      ),
    );
  }
}
