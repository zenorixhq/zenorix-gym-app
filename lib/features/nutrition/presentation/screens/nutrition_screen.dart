import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/features/badges/services/achievement_notification_service.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/suggested_food_section.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/water_intake_card.dart';
import 'package:fitnessapp/features/nutrition/services/nutrition_service.dart';
import 'package:fitnessapp/features/workout/services/workout_service.dart';
import 'package:fitnessapp/shared/widgets/icon_text_badge.dart';
import 'package:fitnessapp/shared/widgets/nutrition/nutrition_stat_card.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/meal/meal_section.dart';
import 'package:fitnessapp/shared/widgets/weekly_calendar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({super.key});

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  void initState() {
    super.initState();
    NutritionService.fetchTodayMealLogs();
    WorkoutService.fetchRecentWorkouts();
    NutritionService.todayTotalsNotifier.addListener(_checkCalorieGoal);
    // Initial check in case target was already met today
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkCalorieGoal());
  }

  @override
  void dispose() {
    NutritionService.todayTotalsNotifier.removeListener(_checkCalorieGoal);
    super.dispose();
  }

  void _checkCalorieGoal() {
    final cals =
        (NutritionService.todayTotalsNotifier.value['calories'] ?? 0).round();
    if (cals >= 2050 && mounted) {
      AchievementNotificationService.notifyCalorieGoalCompleted(
        context,
        consumedCalories: cals,
        targetCalories: 2050,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentMonth = _months[DateTime.now().month - 1];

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
                children: [
                  Text(
                    currentMonth,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      fontFamily: "ClashDisplay",
                    ),
                  ),
                  const IconTextBadge(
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
