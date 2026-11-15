import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/shared/widgets/nutrition/macro_nutrient_card.dart';
import 'package:fitnessapp/shared/widgets/nutrition/nutrition_stat_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hugeicons/hugeicons.dart';
import 'calorie_gauge.dart';

import 'package:fitnessapp/features/nutrition/services/nutrition_service.dart';

class NutritionStatCard extends StatelessWidget {
  final bool showMacros;

  const NutritionStatCard({super.key, this.showMacros = false});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Map<String, double>>(
      valueListenable: NutritionService.todayTotalsNotifier,
      builder: (context, totals, _) {
        final double loggedCalories = totals['calories'] ?? 0;
        final int eatenCalories = loggedCalories > 0 ? loggedCalories.round() : 456;
        final double loggedCarbs = totals['carbs'] ?? 0;
        final int eatenCarbs = loggedCarbs > 0 ? loggedCarbs.round() : 154;
        final double loggedProtein = totals['protein'] ?? 0;
        final int eatenProtein = loggedProtein > 0 ? loggedProtein.round() : 154;
        final double loggedFat = totals['fat'] ?? 0;
        final int eatenFat = loggedFat > 0 ? loggedFat.round() : 154;

        final double carbsProgress = (eatenCarbs / 249.0).clamp(0.05, 1.0);
        final double proteinProgress = (eatenProtein / 249.0).clamp(0.05, 1.0);
        final double fatProgress = (eatenFat / 249.0).clamp(0.05, 1.0);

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
                    value: '1786',
                    unit: 'Cal',
                  ),

                  NutritionStatItem(
                    icon: SvgPicture.asset(
                      'assets/icons/fire.svg',
                      width: 16,
                      height: 16,
                    ),
                    title: 'Burned',
                    value: '569',
                    unit: 'Cal',
                  ),
                ],
              ),
              CalorieGauge(
                consumedCalories: eatenCalories,
                totalCalories: 1786,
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
                        totalValue: '249',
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
                        totalValue: '249',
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
                        totalValue: '249',
                        progress: fatProgress,
                        color: AppColors.orangeLight,
                        icon: "assets/icons/milk_bottle.svg",
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ],
          ),
        );
      },
    );
  }
}
