import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_exercise_card.dart';
import 'package:flutter/material.dart';

class WorkoutListSection extends StatelessWidget {
  final List<WorkoutExercise> exercises;
  final String title;
  final bool isCoachAssigned;

  const WorkoutListSection({
    super.key,
    required this.exercises,
    this.title = "WORKOUT FLOW",
    this.isCoachAssigned = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.lg,
      children: [
        Text(title.toUpperCase(), style: AppTypography.sectionLabel),

        ...exercises.map(
          (exercise) => WorkoutExerciseCard(
            title: exercise.title,
            image: exercise.image,
            exercise: exercise,
            isCoachAssigned: isCoachAssigned,
          ),
        ),
      ],
    );
  }
}
