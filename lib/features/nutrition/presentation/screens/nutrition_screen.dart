import 'package:fitnessapp/core/theme/app_text_styles.dart';
import 'package:fitnessapp/core/widgets/icon_text_badge.dart';
import 'package:fitnessapp/features/home/presentation/widgets/nutrition/nutrition_stat_card.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/weekly_calendar_section.dart';
import 'package:flutter/material.dart';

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
                  IconTextBadge(text: '12 week'),
                ],
              ),
              const SizedBox(height: 20),

              WeeklyCalendarSection(
                // selectedIndex: 2,
                progress: [0.2, 0.6, 0.8, 0.4, 0.9, 0.3, 0.0],
              ),
              const SizedBox(height: 20),

              Text(
                "Nutrition analysis".toUpperCase(),
                style: AppTextStyles.sectionLabel,
              ),
              const SizedBox(height: 12),
              NutritionStatCard(),
            ],
          ),
        ),
      ),
    );
  }
}
