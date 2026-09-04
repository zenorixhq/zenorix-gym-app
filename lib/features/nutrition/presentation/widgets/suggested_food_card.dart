import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/shared/widgets/app_network_image.dart';
import 'package:flutter/material.dart';

class SuggestedFoodCard extends StatelessWidget {
  final String? image;
  final String foodName;
  final String calories;
  final String protein;
  final String carbs;
  final String fat;
  final VoidCallback onTap;

  const SuggestedFoodCard({
    super.key,
    this.image,
    required this.foodName,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(AppRadii.sm),
          bottomRight: Radius.circular(AppRadii.sm),
          topLeft: Radius.circular(AppRadii.xxl),
          topRight: Radius.circular(AppRadii.xxl),
        ),
        highlightColor: AppColors.black.withValues(alpha: 0.04),

        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.xs,
          children: [
            AppNetworkImage(
              imageUrl: image,
              width: double.infinity,
              height: 220,
              fit: BoxFit.cover,
              borderRadius: BorderRadius.circular(AppRadii.xxl),
            ),
            Text(
              foodName,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                fontFamily: "ClashDisplay",
                color: AppColors.black,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _NutritionItem(value: "$calories Kcal"),
                _Divider(),
                _NutritionItem(value: 'Protein: $protein g'),
                _Divider(),
                _NutritionItem(value: 'Carbs: $carbs g'),
                _Divider(),
                _NutritionItem(value: 'Fat: $fat g'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NutritionItem extends StatelessWidget {
  final String value;

  const _NutritionItem({required this.value});

  @override
  Widget build(BuildContext context) {
    return Text(
      value,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.black.withValues(alpha: 0.8),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Text(
      '|',
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.black.withValues(alpha: 0.4),
      ),
    );
  }
}
