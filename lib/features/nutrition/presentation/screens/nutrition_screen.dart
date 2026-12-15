import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/features/badges/services/achievement_notification_service.dart';
import 'package:fitnessapp/features/inbody/models/inbody_record.dart';
import 'package:fitnessapp/features/inbody/presentation/widgets/edit_goal_physique_dialog.dart';
import 'package:fitnessapp/features/inbody/services/inbody_service.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/suggested_food_section.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/water_intake_card.dart';
import 'package:fitnessapp/features/nutrition/services/nutrition_service.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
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
    final members = CoachStudioService.membersNotifier.value;
    final client = members.isNotEmpty
        ? members.firstWhere((m) => m.id == 0, orElse: () => members.first)
        : null;
    final target = client?.assignedDietPlan.calories ?? 2050;
    final cals =
        (NutritionService.todayTotalsNotifier.value['calories'] ?? 0).round();
    if (cals >= target && mounted) {
      AchievementNotificationService.notifyCalorieGoalCompleted(
        context,
        consumedCalories: cals,
        targetCalories: target,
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
                  ValueListenableBuilder<InBodyRecord>(
                    valueListenable: InbodyService.latestRecordNotifier,
                    builder: (_, record, _) {
                      final weeks = record.targetWeeks;
                      return GestureDetector(
                        onTap: () => EditGoalPhysiqueDialog.show(context),
                        child: IconTextBadge(
                          text: '$weeks week',
                          backgroundColor: AppColors.white,
                          borderColor: AppColors.divider,
                          icon: HugeIcons.strokeRoundedStarCircle,
                          iconColor: AppColors.purpleDark,
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              WeeklyCalendar(),
              const SizedBox(height: AppSpacing.xxl),

              // Nutrition Analysis Header with Coach Assigned Diet Tag
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Nutrition analysis".toUpperCase(),
                    style: AppTypography.sectionLabel,
                  ),
                  ValueListenableBuilder<List<CoachMember>>(
                    valueListenable: CoachStudioService.membersNotifier,
                    builder: (context, members, _) {
                      final client = members.isNotEmpty
                          ? members.firstWhere((m) => m.id == 0, orElse: () => members.first)
                          : null;
                      final hasCoachDiet = client?.assignedDietPlan != null;
                      if (!hasCoachDiet) return const SizedBox.shrink();

                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF8B5CF6).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: const Color(0xFF8B5CF6).withValues(alpha: 0.35),
                            width: 1,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_rounded,
                              size: 11,
                              color: Color(0xFF7C3AED),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Coach Assigned Diet',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF7C3AED),
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              NutritionStatCard(showMacros: true),
              const SizedBox(height: AppSpacing.xxl),
              Text("Water".toUpperCase(), style: AppTypography.sectionLabel),
              const SizedBox(height: AppSpacing.lg),
              WaterIntakeCard(),
              const SizedBox(height: AppSpacing.xxl),
              SuggestedFoodSection(),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  const Spacer(),
                  ProActionButton(
                    icon: HugeIcons.strokeRoundedCameraAi,
                    text: "Scan Food",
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
              const SizedBox(height: AppSpacing.xxl),
              MealSection(),
              const SizedBox(height: 140),
            ],
          ),
        ),
      ),
    );
  }
}
