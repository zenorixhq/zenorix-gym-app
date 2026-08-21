import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/nutrition/data/meal_type_config.dart';
import 'package:fitnessapp/features/nutrition/models/meal_food.dart';
import 'package:fitnessapp/features/nutrition/models/meal_type.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/dotted_divider.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/meal/meal_food_item.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class MealCard extends StatelessWidget {
  final MealType type;
  final String consumedCalories;
  final String totalCalories;
  final List<MealFood> foods;

  const MealCard({
    super.key,
    this.type = MealType.breakfast,
    required this.consumedCalories,
    required this.totalCalories,
    required this.foods,
  });

  @override
  Widget build(BuildContext context) {
    final config = mealTypeConfigs[type]!;

    return Container(
      padding: EdgeInsets.all(AppSpacing.lg),

      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.xl),
      ),
      child: Column(
        children: [
          Row(
            children: [
              HugeIcon(
                icon: config.icon,
                size: 24.0,
                color: AppColors.blue,
                strokeWidth: 1.5,
              ),
              SizedBox(width: AppSpacing.sm),
              Text(config.title, style: TextStyle()),
              const Spacer(),

              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '$consumedCalories/',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                        fontFamily: 'ClashDisplay',
                      ),
                    ),
                    TextSpan(
                      text: totalCalories,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                        fontFamily: 'ClashDisplay',
                      ),
                    ),
                    TextSpan(
                      text: ' Cal',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                        fontFamily: 'ClashDisplay',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Column(
            children: List.generate(foods.length, (index) {
              final food = foods[index];

              return Column(
                children: [
                  MealFoodItem(
                    foodName: food.foodName,
                    calories: food.calories,
                    servings: food.servings,
                  ),

                  if (index != foods.length - 1) DottedDivider(),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}
