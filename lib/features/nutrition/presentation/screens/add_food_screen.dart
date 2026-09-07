import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/nutrition/data/nutrition_dummy_data.dart';
import 'package:fitnessapp/features/nutrition/models/food_details_args.dart';
import 'package:fitnessapp/features/nutrition/models/food_model.dart';
import 'package:fitnessapp/features/nutrition/models/meal_type.dart';
import 'package:fitnessapp/features/nutrition/presentation/screens/food_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class AddFoodScreen extends StatelessWidget {
  final MealType mealType;

  const AddFoodScreen({super.key, required this.mealType});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search
              Container(
                height: 59,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Search food...',
                          hintStyle: TextStyle(
                            color: Color(0x4D000000),
                            fontFamily: "ClashDisplay",
                            fontWeight: FontWeight.w500,
                          ),
                          border: InputBorder.none,
                          isCollapsed: true,
                        ),
                      ),
                    ),

                    IconButton(
                      onPressed: () {
                        context.push(AppRoutes.foodScanner);
                      },
                      icon: SvgPicture.asset(
                        "assets/icons/camera.svg",
                        height: 18,
                        width: 20,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 20,
                        minHeight: 20,
                      ),
                      visualDensity: VisualDensity.compact,
                      splashRadius: 20,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              const Text(
                'RECENT SAVED MEAL',
                style: AppTypography.sectionLabel,
              ),

              const SizedBox(height: AppSpacing.lg),

              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: NutritionDummyData.foods.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, index) {
                  final food = NutritionDummyData.foods[index];

                  return _MealCard(food: food, mealType: mealType);
                },
              ),

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}

class _MealCard extends StatelessWidget {
  //todo: if detail page get large no of data split this in to small
  // final String foodName;
  // final String calories;
  // final String servings;
  final FoodModel food;
  final MealType mealType;
  const _MealCard({required this.food, required this.mealType});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    fontFamily: "ClashDisplay",
                    color: Color(0xFF121C2A),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  "${food.calories} kcal • ${food.servingSize} ${food.servingUnit}",
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF4A4455),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              context.push(
                AppRoutes.foodDetails,
                extra: FoodDetailsArgs(
                  food: food,
                  mode: FoodDetailsMode.add,
                  mealType: mealType,
                ),
              );
            },
            icon: const HugeIcon(
              icon: HugeIcons.strokeRoundedPlusSign,
              size: 16,
              color: AppColors.white,
              strokeWidth: 2,
            ),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFF9132DB),
              shape: const CircleBorder(),
              fixedSize: const Size(40, 40),
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}
