import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/nutrition/models/meal_food.dart';
import 'package:fitnessapp/features/nutrition/models/meal_type.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/meal/meal_card.dart';
import 'package:flutter/material.dart';

class MealSection extends StatelessWidget {
  const MealSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Eaten'.toUpperCase(), style: AppTypography.sectionLabel),
        SizedBox(height: AppSpacing.xl),
        MealCard(
          type: MealType.breakfast,
          consumedCalories: '308',
          totalCalories: '426',
          foods: const [
            MealFood(foodName: 'Oatmeal Bowl', calories: '149', servings: '1'),
            MealFood(foodName: 'Oatmeal Bowl', calories: '149', servings: '1'),
            MealFood(foodName: 'Oatmeal Bowl', calories: '149', servings: '1'),

            MealFood(
              foodName: 'Banana Smoothie',
              calories: '159',
              servings: '1',
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.lg),

        MealCard(
          type: MealType.lunch,
          consumedCalories: '520',
          totalCalories: '700',
          foods: [
            MealFood(
              foodName: "Chicken Rice Bowl",
              calories: "320",
              servings: "1",
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.lg),

        MealCard(
          type: MealType.dinner,
          consumedCalories: '430',
          totalCalories: '650',
          foods: [
            MealFood(
              foodName: "Grilled Salmon",
              calories: "280",
              servings: "1",
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.lg),

        MealCard(
          type: MealType.snacks,
          consumedCalories: '140',
          totalCalories: '200',
          foods: const [
            MealFood(foodName: 'Oatmeal Bowl', calories: '149', servings: '1'),

            MealFood(
              foodName: 'Banana Smoothie',
              calories: '159',
              servings: '1',
            ),
          ],
        ),
      ],
    );
  }
}
