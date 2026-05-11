import 'package:fitnessapp/core/theme/app_colors.dart';
import 'package:fitnessapp/core/theme/app_text_styles.dart';
import 'package:fitnessapp/core/widgets/icon_text_badge.dart';
import 'package:fitnessapp/core/widgets/nutrition/nutrition_stat_card.dart';
import 'package:fitnessapp/core/widgets/pro_action_button.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/meal/meal_section.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/weekly_calendar_section.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class NutritionScreen extends StatelessWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  Spacer(),
                  IconTextBadge(
                    text: '12 week',
                    backgroundColor: AppColors.white,
                    borderColor: AppColors.divider,
                    icon: HugeIcons.strokeRoundedStarCircle,
                    iconColor: AppColors.purpleDark,
                  ),
                ],
              ),
              const SizedBox(height: 20),

              WeeklyCalendarSection(
                progress: [0.7, 0.8, 0.8, 0.7, 0.9, 0.5, 0.0],
              ),
              const SizedBox(height: 20),

              Text(
                "Nutrition analysis".toUpperCase(),
                style: AppTextStyles.sectionLabel,
              ),
              const SizedBox(height: 12),
              NutritionStatCard(showMacros: true),
              const SizedBox(height: 20),
              MealSection(),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Spacer(),

                  ProActionButton(
                    icon: HugeIcons.strokeRoundedCameraAi,
                    text: "Snap",
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    onTap: () {},
                  ),
                ],
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}
