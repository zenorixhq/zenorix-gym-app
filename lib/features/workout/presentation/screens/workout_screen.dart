import 'package:fitnessapp/features/workout/presentation/widgets/workout_report_section.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workouts_library_section.dart';
import 'package:flutter/material.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';

class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          child: Column(
            children: [
              WorkoutReportSection(),
              const SizedBox(height: AppSpacing.lg),
              WorkoutsLibrarySection(),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}
