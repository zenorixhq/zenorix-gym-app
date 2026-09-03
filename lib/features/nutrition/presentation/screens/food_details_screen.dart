import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class FoodDetailsScreen extends StatelessWidget {
  const FoodDetailsScreen({super.key});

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
          'Log Food',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.black.withValues(alpha: 0.8),
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.xl),
              child: Image.network(
                'https://placehold.co/600x400/png?text=No+Image',
                width: double.infinity,
                height: 265,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            const Text(
              'Oats',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                fontFamily: "ClashDisplay",
                color: AppColors.black,
                height: 1,
              ),
            ),

            const SizedBox(height: AppSpacing.xs),

            Text(
              '12 May 2025 • Breakfast',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.black.withValues(alpha: 0.7),
              ),
            ),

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
                    '1010g',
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
              children: const [
                _NutritionCard(
                  title: 'Calories',
                  value: '181',
                  unit: "Cal",
                  icon: HugeIcons.strokeRoundedFire,
                ),
                _NutritionCard(
                  title: 'Carbs',
                  value: '38',
                  unit: "g",
                  icon: HugeIcons.strokeRoundedBread01,
                ),
                _NutritionCard(
                  title: 'Protein',
                  value: '48',
                  unit: "g",
                  icon: HugeIcons.strokeRoundedChickenThighs,
                ),
                _NutritionCard(
                  title: 'Fat',
                  value: '50',
                  unit: "g",
                  icon: HugeIcons.strokeRoundedMilkBottle,
                ),
              ],
            ),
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
                color: Color(0xFF000000),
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
