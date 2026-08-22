import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_exercise_card.dart';
import 'package:flutter/material.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';

class WorkoutListSection extends StatelessWidget {
  const WorkoutListSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.lg,
        children: [
          Text("WORKOUT FLOW", style: AppTypography.sectionLabel),
          WorkoutExerciseCard(
            title: 'Bench Press',
            image: 'assets/images/workout/exercise_card_image.png',
          ),
          WorkoutExerciseCard(
            title: 'Incline Dumbbell Press',
            image: 'assets/images/workout/exercise_card_image.png',
          ),
          WorkoutExerciseCard(
            title: 'Chest Fly',
            image: 'assets/images/workout/exercise_card_image.png',
          ),
          WorkoutExerciseCard(
            title: 'Pec Deck Fly',
            image: 'assets/images/workout/exercise_card_image.png',
          ),
          const SizedBox(height: 80,)
        ],
      ),
    );
  }
}
