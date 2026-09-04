import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/suggested_food_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SuggestedFoodSection extends StatelessWidget {
  const SuggestedFoodSection({super.key});

  @override
  Widget build(BuildContext context) {
    final suggestedFoods = [
      {
        'foodName': 'Low-Carb Fat Burner',
        'calories': '320 kcal',
        'protein': '28g',
        'carbs': '18g',
        'fat': '14g',
        'image':
            'https://foodish-api.com/images/butter-chicken/butter-chicken18.jpg',
      },
      {
        'foodName': 'Protein Power Bowl',
        'calories': '450 kcal',
        'protein': '35g',
        'carbs': '42g',
        'fat': '12g',
        'image': "https://foodish-api.com/images/pizza/pizza32.jpg",
      },
      {
        'foodName': 'Protein Power Bowl',
        'calories': '450 kcal',
        'protein': '35g',
        'carbs': '42g',
        'fat': '12g',
        'image': "https://foodish-api.com/images/dessert/dessert27.jpg",
      },
    ];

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
              image: food['image']!,
              foodName: food['foodName']!,
              calories: food['calories']!,
              protein: food['protein']!,
              carbs: food['carbs']!,
              fat: food['fat']!,
              onTap: () {
                context.push(AppRoutes.foddDetails);
              },
            );
          },
        ),
      ],
    );
  }
}
