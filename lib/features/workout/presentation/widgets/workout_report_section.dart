import 'package:fitnessapp/features/workout/presentation/widgets/workout_report_card.dart';
import 'package:flutter/material.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';

class WorkoutReportSection extends StatelessWidget {
  const WorkoutReportSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('REPORT', style: AppTypography.sectionLabel),
        const SizedBox(height: AppSpacing.md),
        WorkoutReportCard()
      ], 
    );
  }
}
