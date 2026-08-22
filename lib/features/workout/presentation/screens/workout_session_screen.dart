import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_exercise_card.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_session_action_card.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_session_progress_card.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';

class WorkoutSessionScreen extends StatelessWidget {
  const WorkoutSessionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,

        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const HugeIcon(
            icon: HugeIcons.strokeRoundedArrowLeft01,
            color: Colors.black,
            size: 24,
          ),
        ),
        title: const Text(
          'Chest Workout',
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),

        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(
          left: AppSpacing.xxl,
          right: AppSpacing.xxl,
          bottom: AppSpacing.xxl,
        ),
        child: Column(
          spacing: AppSpacing.xxl,
          children: [
            WorkoutSessionProgressCard(current: 1, total: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.xl),
              child: Image.asset(
                'assets/images/workout/exercise.png',
                width: double.infinity,
                height: 350,
                fit: BoxFit.cover,
              ),
            ),
            WorkoutSessionActionCard(
              type: WorkoutSessionCardType.exercise,
              setText: 'Set 1/3',
              repsText: '15 Reps',
              recommendedText: '20 kg Recommended',
              onPrevious: () {},
              onPause: () {},
              onNext: () {},
            ),
            Column(
              spacing: AppSpacing.md,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("WORKOUT FLOW", style: AppTypography.sectionLabel),
                WorkoutExerciseCard(
                  title: 'Bench Press',
                  image: 'assets/images/workout/exercise_card_image.png',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
