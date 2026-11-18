import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/badges/services/achievement_notification_service.dart';
import 'package:fitnessapp/features/nutrition/data/meal_type_config.dart';
import 'package:fitnessapp/features/nutrition/models/food_model.dart';
import 'package:fitnessapp/features/nutrition/models/meal_type.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/meal_selection_dialog.dart';
import 'package:fitnessapp/features/nutrition/services/nutrition_service.dart';
import 'package:fitnessapp/shared/widgets/action_success_toast.dart';
import 'package:fitnessapp/shared/widgets/app_network_image.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

enum FoodDetailsMode { view, add }

class FoodDetailsScreen extends StatefulWidget {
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
  State<FoodDetailsScreen> createState() => _FoodDetailsScreenState();
}

class _FoodDetailsScreenState extends State<FoodDetailsScreen> {
  bool _isLogging = false;

  void _checkAndCelebrateCalorieGoal(BuildContext context) {
    final totalCals =
        (NutritionService.todayTotalsNotifier.value['calories'] ?? 0).round();
    if (totalCals >= 2050) {
      AchievementNotificationService.notifyCalorieGoalCompleted(
        context,
        consumedCalories: totalCals,
        targetCalories: 2050,
      );
    }
  }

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
          widget.mode == FoodDetailsMode.add ? 'Log Food' : 'Food Details',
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
              imageUrl: widget.food.image,
              width: double.infinity,
              height: 265,
              fit: BoxFit.cover,
              borderRadius: BorderRadius.circular(AppRadii.xl),
            ),

            const SizedBox(height: AppSpacing.xxl),

            Text(
              widget.food.name,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                fontFamily: "ClashDisplay",
                color: AppColors.black,
                height: 1,
              ),
            ),

            if (widget.dateText != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                widget.dateText!,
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
                    '${widget.food.servingSize}${widget.food.servingUnit}',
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
                  value: "${widget.food.calories}",
                  unit: "Cal",
                  icon: "assets/icons/fire.svg",
                ),
                _NutritionCard(
                  title: 'Carbs',
                  value: '${widget.food.carbs}',
                  unit: "g",
                  icon: "assets/icons/bread.svg",
                ),
                _NutritionCard(
                  title: 'Protein',
                  value: '${widget.food.protein}',
                  unit: "g",
                  icon: "assets/icons/chicken_leg.svg",
                ),
                _NutritionCard(
                  title: 'Fat',
                  value: '${widget.food.fat}',
                  unit: "g",
                  icon: "assets/icons/milk_bottle.svg",
                ),
              ],
            ),

            if (widget.mode == FoodDetailsMode.add) ...[
              const SizedBox(height: AppSpacing.xxl),

              SizedBox(
                width: double.infinity,
                child: ProActionButton(
                  text: _isLogging
                      ? 'Saving to Cloud...'
                      : (widget.mealType != null
                          ? "Add ${mealTypeConfigs[widget.mealType]!.title}"
                          : 'Log'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xxl,
                    vertical: AppSpacing.lg,
                  ),
                  fontSize: 16,
                  radius: AppRadii.lg,
                  onTap: _isLogging
                      ? () {}
                      : () async {
                          if (widget.mealType != null) {
                            setState(() => _isLogging = true);
                            await NutritionService.logMeal(
                              mealType: widget.mealType!,
                              food: widget.food,
                            );

                            if (!mounted) return;
                            setState(() => _isLogging = false);

                            await ActionSuccessToast.show(
                              context: context,
                              imageAsset:
                                  'assets/images/toast/success_food_image.png',
                              title: "Food Logged",
                              message: "Saved to your daily nutrition log!",
                              badgeText:
                                  "${widget.food.name} • ${widget.food.servingSize}${widget.food.servingUnit}",
                              onClose: () {
                                if (context.mounted) {
                                  context.go(AppRoutes.home, extra: 3);
                                }
                              },
                            );
                            if (!mounted) return;
                            context.go(AppRoutes.home, extra: 3);
                            _checkAndCelebrateCalorieGoal(context);
                          } else {
                            await MealSelectionDialog.show(
                              context: context,
                              onLog: (selectedMeal) async {
                                setState(() => _isLogging = true);
                                await NutritionService.logMeal(
                                  mealType: selectedMeal,
                                  food: widget.food,
                                );

                                if (!mounted) return;
                                setState(() => _isLogging = false);

                                await ActionSuccessToast.show(
                                  context: context,
                                  imageAsset:
                                      'assets/images/toast/success_food_image.png',
                                  title: "Food Logged",
                                  message: "Saved to your daily nutrition log!",
                                  badgeText:
                                      "${widget.food.name} • ${widget.food.servingSize}${widget.food.servingUnit}",
                                  onClose: () {
                                    if (context.mounted) {
                                      context.go(AppRoutes.home, extra: 3);
                                    }
                                  },
                                );
                                if (!mounted) return;
                                context.go(AppRoutes.home, extra: 3);
                                _checkAndCelebrateCalorieGoal(context);
                              },
                            );
                          }
                        },
                ),
              ),
            ],
            if (widget.mode == FoodDetailsMode.view && widget.food.id.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xxl),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await NutritionService.deleteMealLog(widget.food.id);
                    if (context.mounted) {
                      context.pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${widget.food.name} removed from log.'),
                          backgroundColor: AppColors.black,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 18),
                  label: const Text(
                    'Remove from Log',
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'ClashDisplay',
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.redAccent, width: 1.2),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                    ),
                  ),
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
  final String icon;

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
              SvgPicture.asset(icon, width: 12, height: 12),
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
