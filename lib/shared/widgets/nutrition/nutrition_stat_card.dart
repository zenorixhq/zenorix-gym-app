import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/shared/widgets/nutrition/macro_nutrient_card.dart';
import 'package:fitnessapp/shared/widgets/nutrition/nutrition_stat_item.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'calorie_gauge.dart';

class NutritionStatCard extends StatelessWidget {
  final bool showMacros;

  const NutritionStatCard({super.key, this.showMacros = false});

  @override
  Widget build(BuildContext context) {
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
            children: const [
              NutritionStatItem(
                icon: HugeIcon(
                  icon: HugeIcons.strokeRoundedRestaurant01,
                  size: 16.0,
                  color: AppColors.blue,
                  strokeWidth: 1.8,
                ),

                // iconColor: AppColors.blue,
                title: 'Eaten',
                value: '456',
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
                icon: HugeIcon(
                  icon: HugeIcons.strokeRoundedFire,
                  size: 16.0,
                  color: AppColors.pink,
                  strokeWidth: 1.8,
                ),

                title: 'Burned',
                value: '569',
                unit: 'Cal',
              ),
            ],
          ),
          CalorieGauge(consumedCalories: 750,totalCalories: 1600,),

          if (showMacros) ...[
            const SizedBox(height: AppSpacing.lg),

            Divider(color: AppColors.divider),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: const [
                Expanded(
                  child: MacroNutrientCard(
                    title: 'Carbs',
                    currentValue: '154',
                    totalValue: '249',
                    progress: 0.3,
                    color: AppColors.amberLight,
                    icon: HugeIcon(
                      icon: HugeIcons.strokeRoundedBread01,
                      size: 12,
                      color: AppColors.amberDark,
                      strokeWidth: 2.8,
                    ),
                  ),
                ),

                SizedBox(width: AppSpacing.xxxl),

                Expanded(
                  child: MacroNutrientCard(
                    title: 'Protein',
                    currentValue: '154',
                    totalValue: '249',
                    progress: 0.6,
                    color: AppColors.limeLight,
                    icon: HugeIcon(
                      icon: HugeIcons.strokeRoundedChickenThighs,
                      size: 12,
                      color: AppColors.limeDark,
                      strokeWidth: 2.8,
                    ),
                  ),
                ),

                SizedBox(width: AppSpacing.xxxl),

                Expanded(
                  child: MacroNutrientCard(
                    title: 'Fat',
                    currentValue: '154',
                    totalValue: '249',
                    progress: 0.3,
                    color: AppColors.orangeLight,
                    icon: HugeIcon(
                      icon: HugeIcons.strokeRoundedMilkBottle,
                      size: 12,
                      color: AppColors.orangeDark,
                      strokeWidth: 2.8,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ],
      ),
    );
  }
}
