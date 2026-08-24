import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_exercise_card.dart';
import 'package:flutter/material.dart';

class WorkoutListSection extends StatelessWidget {
  final List<WorkoutExercise> exercises;

  const WorkoutListSection({super.key, required this.exercises});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.lg,
        children: [
          Text('WORKOUT FLOW', style: AppTypography.sectionLabel),

          ...exercises.map(
            (exercise) => WorkoutExerciseCard(
              title: exercise.title,
              image: exercise.image,
            ),
          ),

          const SizedBox(height: 80),
        ],
      ),
    );
  }
}
