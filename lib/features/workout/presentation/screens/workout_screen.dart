import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/features/workout/data/workout_dummy_data.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/recent_workouts_section.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/rest_day_recovery_card.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_list_section.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_report_section.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workouts_library_section.dart';
import 'package:fitnessapp/shared/widgets/weekly_calendar.dart';
import 'package:fitnessapp/shared/widgets/icon_text_badge.dart';
import 'package:flutter/material.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:hugeicons/hugeicons.dart';

class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({super.key});

  static const List<String> _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];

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
              const WeeklyCalendar(),
              const SizedBox(height: AppSpacing.lg),
              const RestDayRecoveryCard(),
              const SizedBox(height: AppSpacing.xxl),
              WorkoutReportSection(),
              const SizedBox(height: AppSpacing.xxl),
              const RecentWorkoutsSection(),
              const SizedBox(height: AppSpacing.xxl),
              WorkoutListSection(
                title: "Upcoming workouts",
                exercises: WorkoutDummyData.chestWorkout,
              ),
              const SizedBox(height: AppSpacing.xxl),
              WorkoutsLibrarySection(),
              const SizedBox(height: 140),
            ],
          ),
        ),
      ),
    );
  }
}
