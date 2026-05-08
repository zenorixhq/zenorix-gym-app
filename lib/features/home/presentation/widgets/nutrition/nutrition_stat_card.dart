import 'package:fitnessapp/core/theme/app_colors.dart';
import 'package:fitnessapp/features/home/presentation/widgets/nutrition/nutrition_stat_item.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'calorie_gauge.dart';

class NutritionStatCard extends StatelessWidget {
  const NutritionStatCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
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
                style: TextStyle(fontSize: 10, color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Row(
            children: const [
              NutritionStatItem(
                icon: HugeIcon(
                  icon: HugeIcons.strokeRoundedRestaurant01,
                  size: 16.0,
                  color: AppColors.blue,
                  strokeWidth: 1.5,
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
                  strokeWidth: 1.5,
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
                  strokeWidth: 1.5,
                ),

                title: 'Burned',
                value: '569',
                unit: 'Cal',
              ),
            ],
          ),
          CalorieGauge(),
        ],
      ),
    );
  }
}
