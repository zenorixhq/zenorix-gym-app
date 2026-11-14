import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/suggested_food_section.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/water_intake_card.dart';
import 'package:fitnessapp/shared/widgets/icon_text_badge.dart';
import 'package:fitnessapp/shared/widgets/nutrition/nutrition_stat_card.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/meal/meal_section.dart';
import 'package:fitnessapp/shared/widgets/weekly_calendar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class NutritionScreen extends StatelessWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    "May",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      fontFamily: "ClashDisplay",
                    ),
                  ),
                  IconTextBadge(
                    text: '12 week',
                    backgroundColor: AppColors.white,
                    borderColor: AppColors.divider,
                    icon: HugeIcons.strokeRoundedStarCircle,
                    iconColor: AppColors.purpleDark,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              WeeklyCalendar(),
              const SizedBox(height: AppSpacing.xxl),

              Text(
                "Nutrition analysis".toUpperCase(),
                style: AppTypography.sectionLabel,
              ),
              const SizedBox(height: AppSpacing.lg),
              NutritionStatCard(showMacros: true),
              const SizedBox(height: AppSpacing.xxl),
              Text("Water".toUpperCase(), style: AppTypography.sectionLabel),
              const SizedBox(height: AppSpacing.lg),
              WaterIntakeCard(),
              const SizedBox(height: AppSpacing.xxl),
              SuggestedFoodSection(),
              const SizedBox(height: AppSpacing.xxl),
              MealSection(),
              const SizedBox(height: AppSpacing.xxl),
              Row(
                children: [
                  const Spacer(),

                  ProActionButton(
                    icon: HugeIcons.strokeRoundedCameraAi,
                    text: "Snap",
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: 10,
                    ),
                    onTap: () {
                      context.push(AppRoutes.foodScanner);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 140),
            ],
          ),
        ),
      ),
    );
  }
}
