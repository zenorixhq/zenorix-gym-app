import 'dart:ui';

import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/nutrition/data/meal_type_config.dart';
import 'package:fitnessapp/features/nutrition/models/meal_type.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MealSelectionDialog extends StatefulWidget {
  final Future<void> Function(MealType) onLog;

  const MealSelectionDialog({super.key, required this.onLog});

  static Future<void> show({
    required BuildContext context,
    required Future<void> Function(MealType) onLog,
  }) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Select meal',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, animation, secondaryAnimation) {
        return MealSelectionDialog(onLog: onLog);
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }

  @override
  State<MealSelectionDialog> createState() => _MealSelectionDialogState();
}

class _MealSelectionDialogState extends State<MealSelectionDialog> {
  MealType? selectedMeal = MealType.breakfast;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          // Background blur
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(color: Colors.black.withValues(alpha: 0.35)),
            ),
          ),

          // Dialog
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.xxl),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "Log meal to ?",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'ClashDisplay',
                        color: AppColors.black,
                      ),
                    ),

                    // const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Where do you want this?',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.black.withValues(alpha: 0.8),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xxl),

                    Column(
                      spacing: 10,
                      children: MealType.values.map((type) {
                        final config = mealTypeConfigs[type]!;
                        final isSelected = selectedMeal == type;

                        return InkWell(
                          borderRadius: BorderRadius.circular(AppRadii.xl),
                          onTap: () {
                            setState(() {
                              selectedMeal = type;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFCF8FF),
                              borderRadius: BorderRadius.circular(AppRadii.xl),
                              border: Border.all(
                                color: isSelected
                                    ? Color(0xFF7628B3)
                                    : AppColors.black.withValues(alpha: 0.3),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                // Meal icon
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isSelected
                                        ? const Color(0xFF581C87)
                                        : Colors.transparent,
                                  ),
                                  child: Center(
                                    child: SvgPicture.asset(
                                      config.icon,
                                      width: 16,
                                      height: 16,
                                      colorFilter: ColorFilter.mode(
                                        isSelected
                                            ? AppColors.white
                                            : AppColors.black.withValues(
                                                alpha: 0.6,
                                              ),
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(width: AppSpacing.lg),

                                // Meal name
                                Expanded(
                                  child: Text(
                                    config.title,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                      fontFamily: "ClashDisplay",
                                      color: isSelected
                                          ? const Color(0xFF581C87)
                                          : AppColors.black.withValues(
                                              alpha: 0.8,
                                            ),
                                    ),
                                  ),
                                ),

                                // Radio/check circle
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isSelected
                                        ? const Color(0xFF9132DB)
                                        : Colors.transparent,
                                    border: isSelected
                                        ? null
                                        : Border.all(
                                            color: AppColors.black.withValues(
                                              alpha: 0.3,
                                            ),
                                            width: 1,
                                          ),
                                  ),
                                  child: isSelected
                                      ? const Icon(
                                          Icons.check,
                                          size: 14,
                                          color: AppColors.white,
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    SizedBox(
                      width: double.infinity,
                      child: ProActionButton(
                        text: 'Log',
                        onTap: () async {
                          if (selectedMeal == null) return;

                          final meal = selectedMeal!;

                          Navigator.of(context).pop();

                          await widget.onLog(meal);
                        },
                        padding: EdgeInsets.symmetric(
                          vertical: AppSpacing.lg,
                          horizontal: AppSpacing.xl,
                        ),
                        fontSize: 16,
                        radius: AppRadii.lg,
                      ),
                    ),

                    const SizedBox(height: AppSpacing.smd),

                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
