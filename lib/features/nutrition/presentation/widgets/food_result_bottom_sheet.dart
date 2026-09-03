import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/shared/widgets/action_success_toast.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class FoodResultBottomSheet extends StatelessWidget {
  final String imagePath;

  const FoodResultBottomSheet({
    super.key,
    this.imagePath = 'https://placehold.co/600x400/png?text=No+Image',
  });

  @override
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xxxl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xxl,
              children: [
                Center(
                  child: Container(
                    width: 48,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFF4B5563),
                      borderRadius: BorderRadius.circular(AppRadii.full),
                    ),
                  ),
                ),

                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      child: Image.network(
                        imagePath,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) {
                          return Container(
                            width: 64,
                            height: 64,
                            color: Colors.grey.shade800,
                          );
                        },
                      ),
                    ),

                    const SizedBox(width: AppSpacing.lg),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppSpacing.xs,
                        children: [
                          const Text(
                            "Lay's® Classic Potato Chips",
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              fontFamily: "ClashDisplay",
                            ),
                          ),
                          Text(
                            "FreshMart • 170 g container",
                            style: TextStyle(
                              color: AppColors.white.withValues(alpha: 0.8),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                Row(
                  children: [
                    _NutritionItem(value: '90', label: 'KCAL'),
                    const SizedBox(width: AppSpacing.md),
                    _NutritionItem(value: '16g', label: 'PROTEIN'),
                    const SizedBox(width: AppSpacing.md),
                    _NutritionItem(value: '6g', label: 'CARBS'),
                    const SizedBox(width: AppSpacing.md),
                    _NutritionItem(value: '0g', label: 'FAT'),
                  ],
                ),

                Container(
                  height: 64,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                  ),
                  child: Row(
                    spacing: AppSpacing.lg,
                    children: [
                      const Expanded(
                        child: Text(
                          'Servings',
                          style: TextStyle(
                            color: Color(0xFFD1D5DB),
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            fontFamily: "ClashDisplay",
                          ),
                        ),
                      ),

                      _CircleButton(
                        icon: HugeIcons.strokeRoundedMinusSign,
                        onPressed: () {},
                      ),

                      const Text(
                        '1',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          fontFamily: "ClashDisplay",
                        ),
                      ),

                      _CircleButton(
                        icon: HugeIcons.strokeRoundedPlusSign,
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),

                SizedBox(
                  width: double.infinity,
                  child: ProActionButton(
                    text: "Add to Snack",
                    onTap: () async {
                      await ActionSuccessToast.show(
                        context: context,
                        imageAsset: 'assets/images/toast/success_food_image.png',
                        title: "Food Logged",
                        message: "Your food is logged",
                        badgeText: "Chicken Breast • 100g",
                      );
                      if (!context.mounted) return;
                      context.go(AppRoutes.home, extra: 3);
                    },
                    fontSize: 16,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xxl,
                      vertical: AppSpacing.xl,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NutritionItem extends StatelessWidget {
  final String value;
  final String label;

  const _NutritionItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 66,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                fontFamily: "ClashDisplay",
              ),
            ),
            Text(
              label.toUpperCase(),
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.6),
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final dynamic icon;
  final VoidCallback onPressed;

  const _CircleButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white.withValues(alpha: 0.1),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 32,
          height: 32,
          child: Center(
            child: HugeIcon(
              icon: icon,
              size: 16,
              color: AppColors.white.withValues(alpha: 0.9),
              strokeWidth: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}
