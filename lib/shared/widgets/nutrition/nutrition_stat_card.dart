import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/nutrition/services/nutrition_service.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/workout/services/workout_service.dart';
import 'package:fitnessapp/shared/widgets/nutrition/macro_nutrient_card.dart';
import 'package:fitnessapp/shared/widgets/nutrition/nutrition_stat_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hugeicons/hugeicons.dart';
import 'calorie_gauge.dart';

class NutritionStatCard extends StatelessWidget {
  final bool showMacros;

  const NutritionStatCard({super.key, this.showMacros = false});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<CoachMember>>(
      valueListenable: CoachStudioService.membersNotifier,
      builder: (context, members, _) {
        final client = members.isNotEmpty
            ? members.firstWhere((m) => m.id == 0, orElse: () => members.first)
            : null;
        final dietPlan = client?.assignedDietPlan ??
            const CoachDietPlan(
              calories: 2450,
              protein: 175,
              carbs: 260,
              fat: 70,
              waterLiters: 3.5,
              notes: 'High carb pre-workout window; 5g creatine daily with meal 1.',
            );

        final int dailyGoalCalories = dietPlan.calories;
        final int dailyCarbsGoal = dietPlan.carbs;
        final int dailyProteinGoal = dietPlan.protein;
        final int dailyFatGoal = dietPlan.fat;

        return ValueListenableBuilder<Map<String, double>>(
          valueListenable: NutritionService.todayTotalsNotifier,
          builder: (context, totals, _) {
            final double loggedCalories = totals['calories'] ?? 0;
            final int eatenCalories = loggedCalories.round();
            final double loggedCarbs = totals['carbs'] ?? 0;
            final int eatenCarbs = loggedCarbs.round();
            final double loggedProtein = totals['protein'] ?? 0;
            final int eatenProtein = loggedProtein.round();
            final double loggedFat = totals['fat'] ?? 0;
            final int eatenFat = loggedFat.round();

            final double carbsProgress = dailyCarbsGoal > 0
                ? (eatenCarbs / dailyCarbsGoal).clamp(0.0, 1.0)
                : 0.0;
            final double proteinProgress = dailyProteinGoal > 0
                ? (eatenProtein / dailyProteinGoal).clamp(0.0, 1.0)
                : 0.0;
            final double fatProgress = dailyFatGoal > 0
                ? (eatenFat / dailyFatGoal).clamp(0.0, 1.0)
                : 0.0;

        return ValueListenableBuilder<int>(
          valueListenable: WorkoutService.todayCaloriesBurnedNotifier,
          builder: (context, burnedCalories, _) {
            return Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppRadii.xl),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          HugeIcon(
                            icon: HugeIcons.strokeRoundedLeaf01,
                            size: 14.0,
                            color: AppColors.textMuted,
                            strokeWidth: 1.5,
                          ),
                          Text(
                            ' Calorie Intake'.toUpperCase(),
                            style: AppTypography.labelSmall,
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFF8B5CF6).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                            color: const Color(0xFF8B5CF6).withValues(alpha: 0.3),
                            width: 0.8,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_rounded,
                              size: 10,
                              color: Color(0xFF7C3AED),
                            ),
                            SizedBox(width: 3),
                            Text(
                              'Coach Assigned Diet',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF7C3AED),
                                letterSpacing: 0.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  Row(
                    children: [
                      NutritionStatItem(
                        icon: HugeIcon(
                          icon: HugeIcons.strokeRoundedRestaurant01,
                          size: 16.0,
                          color: AppColors.blue,
                          strokeWidth: 1.8,
                        ),
                        title: 'Eaten',
                        value: '$eatenCalories',
                        unit: 'Cal',
                      ),

                      NutritionStatItem(
                        icon: HugeIcon(
                          icon: HugeIcons.strokeRoundedTarget02,
                          size: 16.0,
                          color: AppColors.teal,
                          strokeWidth: 1.8,
                        ),
                        title: 'Daily Goal',
                        value: '$dailyGoalCalories',
                        unit: 'Cal',
                      ),

                      NutritionStatItem(
                        icon: SvgPicture.asset(
                          'assets/icons/fire.svg',
                          width: 16,
                          height: 16,
                        ),
                        title: 'Burned',
                        value: '$burnedCalories',
                        unit: 'Cal',
                      ),
                    ],
                  ),
                  CalorieGauge(
                    consumedCalories: eatenCalories,
                    totalCalories: dailyGoalCalories,
                    burnedCalories: burnedCalories,
                  ),

                  if (showMacros) ...[
                    const SizedBox(height: AppSpacing.lg),

                    Divider(color: AppColors.divider),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: MacroNutrientCard(
                            title: 'Carbs',
                            currentValue: '$eatenCarbs',
                            totalValue: '$dailyCarbsGoal',
                            progress: carbsProgress,
                            color: AppColors.amberLight,
                            icon: "assets/icons/bread.svg",
                          ),
                        ),

                        const SizedBox(width: AppSpacing.xxxl),

                        Expanded(
                          child: MacroNutrientCard(
                            title: 'Protein',
                            currentValue: '$eatenProtein',
                            totalValue: '$dailyProteinGoal',
                            progress: proteinProgress,
                            color: AppColors.limeLight,
                            icon: "assets/icons/chicken_leg.svg",
                          ),
                        ),

                        const SizedBox(width: AppSpacing.xxxl),

                        Expanded(
                          child: MacroNutrientCard(
                            title: 'Fat',
                            currentValue: '$eatenFat',
                            totalValue: '$dailyFatGoal',
                            progress: fatProgress,
                            color: AppColors.orangeLight,
                            icon: "assets/icons/milk_bottle.svg",
                          ),
                        ),
                      ],
                    ),
                    if (dietPlan.notes.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAF5FF),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFFE9D5FF),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Text('💬 ', style: TextStyle(fontSize: 11)),
                            Expanded(
                              child: Text(
                                'Coach note: "${dietPlan.notes}"',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: Color(0xFF581C87),
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  },
);
  }
}
