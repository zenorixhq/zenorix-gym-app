import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/nutrition/models/food_details_args.dart';
import 'package:fitnessapp/features/nutrition/models/food_model.dart';
import 'package:fitnessapp/features/nutrition/presentation/screens/food_details_screen.dart';
import 'package:fitnessapp/features/nutrition/services/nutrition_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class MealFoodItem extends StatelessWidget {
  final FoodModel food;

  const MealFoodItem({super.key, required this.food});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        final date = NutritionService.selectedDateNotifier.value;
        const months = [
          'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
        ];
        final dateStr = '${date.day} ${months[date.month - 1]} ${date.year}';
        context.push(
          AppRoutes.foodDetails,
          extra: FoodDetailsArgs(
            food: food,
            mode: FoodDetailsMode.view,
            dateText: dateStr,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(food.name, style: AppTypography.bodyMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${food.calories.round()} Cal',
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
