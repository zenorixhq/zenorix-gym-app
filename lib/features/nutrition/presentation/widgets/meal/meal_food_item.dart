import 'package:fitnessapp/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class MealFoodItem extends StatelessWidget {
  final String foodName;
  final String calories;
  final String servings;
  const MealFoodItem({
    super.key,
    required this.foodName,
    required this.calories,
    required this.servings,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  foodName,
                  style: TextStyle(fontSize: 16, color: AppColors.textPrimary),
                ),
                SizedBox(height: 4),
                Text(
                  '$calories Cal, $servings Serving',
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'ClashDisplay',
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          HugeIcon(
            icon: HugeIcons.strokeRoundedMoreHorizontal,
            size: 24.0,
            color: AppColors.textSecondary,
            strokeWidth: 2.0,
          ),
        ],
      ),
    );
  }
}
