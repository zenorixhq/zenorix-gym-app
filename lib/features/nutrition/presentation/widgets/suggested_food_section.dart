import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/nutrition/data/fitness_food_database.dart';
import 'package:fitnessapp/features/nutrition/models/food_details_args.dart';
import 'package:fitnessapp/features/nutrition/presentation/screens/food_details_screen.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/suggested_food_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SuggestedFoodSection extends StatelessWidget {
  const SuggestedFoodSection({super.key});

  @override
  Widget build(BuildContext context) {
    final suggestedFoods = FitnessFoodDatabase.stapleFoods.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("SUGGESTED FOOD", style: AppTypography.sectionLabel),
        const SizedBox(height: AppSpacing.lg),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: suggestedFoods.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xl),
          itemBuilder: (context, index) {
            final food = suggestedFoods[index];

            return SuggestedFoodCard(
              image: food.image,
              foodName: food.name,
              calories: "${food.calories}",
              protein: "${food.protein}",
              carbs: "${food.carbs}",
              fat: "${food.fat}",
              onTap: () {
                context.push(
                  AppRoutes.foodDetails,
                  extra: FoodDetailsArgs(food: food, mode: FoodDetailsMode.add),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
