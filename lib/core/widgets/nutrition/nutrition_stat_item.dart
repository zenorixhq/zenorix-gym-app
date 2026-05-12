import 'package:fitnessapp/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class NutritionStatItem extends StatelessWidget {
  final Widget icon;
  final String title;
  final String value;
  final String unit;

  const NutritionStatItem({
    super.key,
    required this.icon,

    required this.title,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              const SizedBox(width: 4),

              Text(
                title,
                style: TextStyle(fontSize: 14, color: AppColors.textDarkMuted),
              ),
            ],
          ),

          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,

            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontFamily: 'ClashDisplay',
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'ClashDisplay',
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
