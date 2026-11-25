import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/features/badges/services/achievement_notification_service.dart';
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

  Widget _buildDietPill(String label, Color accentColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: accentColor.withValues(alpha: 0.35), width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: accentColor,
        ),
      ),
    );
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

              // Coach Assigned Nutrition Plan Banner
              ValueListenableBuilder<List<CoachMember>>(
                valueListenable: CoachStudioService.membersNotifier,
                builder: (context, members, _) {
                  final client = members.isNotEmpty
                      ? members.firstWhere((m) => m.id == 0, orElse: () => members.first)
                      : null;
                  final dietPlan = client?.assignedDietPlan;
                  if (dietPlan == null) return const SizedBox.shrink();

                  return Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.xxl),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E1528), Color(0xFF130D1B)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(AppRadii.xl),
                      border: Border.all(
                        color: const Color(0xFF8B5CF6).withValues(alpha: 0.35),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF7C3AED).withValues(alpha: 0.15),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: const Color(0xFF7C3AED).withValues(alpha: 0.25),
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFF8B5CF6), width: 1),
                              ),
                              child: const Center(
                                child: Text(
                                  'GM',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'COACH ASSIGNED DIET',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.8,
                                      color: Color(0xFFE9D5FF),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  const Text(
                                    'Coach Georgia Miller',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                      fontFamily: 'ClashDisplay',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: const Color(0xFF10B981), width: 1),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.check_circle_rounded, size: 11, color: Color(0xFF10B981)),
                                  SizedBox(width: 4),
                                  Text(
                                    'ACTIVE',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.5,
                                      color: Color(0xFF10B981),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Macro Target Pills
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _buildDietPill('🎯 ${dietPlan.calories} kcal', const Color(0xFFFBBF24)),
                            _buildDietPill('🍗 ${dietPlan.protein}g Protein', const Color(0xFF60A5FA)),
                            _buildDietPill('🍚 ${dietPlan.carbs}g Carbs', const Color(0xFF34D399)),
                            _buildDietPill('🥑 ${dietPlan.fat}g Fat', const Color(0xFFF472B6)),
                            _buildDietPill('💧 ${dietPlan.waterLiters}L Water', const Color(0xFF38BDF8)),
                          ],
                        ),

                        if (dietPlan.notes.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.08),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('💬 ', style: TextStyle(fontSize: 12)),
                                Expanded(
                                  child: Text(
                                    'Coach cue: "${dietPlan.notes}"',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFFE2E8F0),
                                      fontStyle: FontStyle.italic,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),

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
