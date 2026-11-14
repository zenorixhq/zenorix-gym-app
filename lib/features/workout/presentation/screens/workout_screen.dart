import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/features/workout/data/workout_dummy_data.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/recent_workouts_section.dart';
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
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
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
