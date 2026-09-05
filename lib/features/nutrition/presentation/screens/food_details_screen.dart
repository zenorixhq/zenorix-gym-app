import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/nutrition/data/meal_type_config.dart';
import 'package:fitnessapp/features/nutrition/models/food_model.dart';
import 'package:fitnessapp/features/nutrition/models/meal_type.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/meal_selection_dialog.dart';
import 'package:fitnessapp/shared/widgets/action_success_toast.dart';
import 'package:fitnessapp/shared/widgets/app_network_image.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

enum FoodDetailsMode { view, add }

class FoodDetailsScreen extends StatelessWidget {
  final FoodDetailsMode mode;
  final FoodModel food;
  final String? dateText;
  final MealType? mealType;

  const FoodDetailsScreen({
    super.key,
    this.mode = FoodDetailsMode.view,
    required this.food,
    this.dateText,
    this.mealType,
  });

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
        title: Text(
          mode == FoodDetailsMode.add ? 'Log Food' : 'Food Details',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.black.withValues(alpha: 0.8),
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppNetworkImage(
              imageUrl: food.image,
              width: double.infinity,
              height: 265,
              fit: BoxFit.cover,
              borderRadius: BorderRadius.circular(AppRadii.xl),
            ),

            const SizedBox(height: AppSpacing.xxl),

            Text(
              food.name,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                fontFamily: "ClashDisplay",
                color: AppColors.black,
                height: 1,
              ),
            ),

            if (dateText != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                dateText!,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.black.withValues(alpha: 0.7),
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.md),

            const Text('SERVING SIZE', style: AppTypography.sectionLabel),

            const SizedBox(height: AppSpacing.smd),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadii.xl),
              ),
              child: Row(
                children: [
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedBalanceScale,
                    size: 23,
                    color: AppColors.black.withValues(alpha: 0.6),
                    strokeWidth: 2.0,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    '${food.servingSize}${food.servingUnit}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.black.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.xxl),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 2,
              children: [
                _NutritionCard(
                  title: 'Calories',
                  value: "${food.calories}",
                  unit: "Cal",
                  icon: HugeIcons.strokeRoundedFire,
                ),
                _NutritionCard(
                  title: 'Carbs',
                  value: '${food.carbs}',
                  unit: "g",
                  icon: HugeIcons.strokeRoundedBread01,
                ),
                _NutritionCard(
                  title: 'Protein',
                  value: '${food.protein}',
                  unit: "g",
                  icon: HugeIcons.strokeRoundedChickenThighs,
                ),
                _NutritionCard(
                  title: 'Fat',
                  value: '${food.fat}',
                  unit: "g",
                  icon: HugeIcons.strokeRoundedMilkBottle,
                ),
              ],
            ),

            if (mode == FoodDetailsMode.add) ...[
              const SizedBox(height: AppSpacing.xxl),

              SizedBox(
                width: double.infinity,
                child: ProActionButton(
                  text: mealType != null
                      ? "Add ${mealTypeConfigs[mealType]!.title}"
                      : 'Log',
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xxl,
                    vertical: AppSpacing.lg,
                  ),
                  fontSize: 16,
                  radius: AppRadii.lg,
                  onTap: () async {
                    if (mealType != null) {
                      await ActionSuccessToast.show(
                        context: context,
                        imageAsset:
                            'assets/images/toast/success_food_image.png',
                        title: "Food Logged",
                        message: "Your food is logged",
                        badgeText:
                            "${food.name} • ${food.servingSize}${food.servingUnit}",
                      );
                      if (!context.mounted) return;
                      context.go(AppRoutes.home, extra: 3);
                    } else {
                      await MealSelectionDialog.show(
                        context: context,
                        onLog: (selectedMeal) async {
                          await ActionSuccessToast.show(
                            context: context,
                            imageAsset:
                                'assets/images/toast/success_food_image.png',
                            title: "Food Logged",
                            message: "Your food is logged",
                            badgeText:
                                "${food.name} • ${food.servingSize}${food.servingUnit}",
                          );
                          if (!context.mounted) return;
                          context.go(AppRoutes.home, extra: 3);
                        },
                      );
                    }
                  },
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}

class _NutritionCard extends StatelessWidget {
  final String title;
  final String value;
  final String unit;
  final dynamic icon;

  const _NutritionCard({
    required this.title,
    required this.value,
    required this.unit,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: AppSpacing.xs,
            children: [
              HugeIcon(
                icon: icon,
                size: 14.0,
                color: const Color(0xFF000000),
                strokeWidth: 2.5,
              ),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.black.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: AppColors.black.withValues(alpha: 0.8),
                    fontFamily: "ClashDisplay",
                  ),
                ),
                TextSpan(
                  text: " $unit",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
