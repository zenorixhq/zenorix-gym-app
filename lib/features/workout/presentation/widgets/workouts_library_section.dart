import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/workout/models/workout_program.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/create_routine_sheet.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_library_card.dart';
import 'package:fitnessapp/features/workout/services/custom_routine_service.dart';
import 'package:fitnessapp/features/workout/services/workout_library_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';

class WorkoutsLibrarySection extends StatelessWidget {
  const WorkoutsLibrarySection({super.key});

  @override
  Widget build(BuildContext context) {
    final programs = WorkoutLibraryService.programs;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('WORKOUT LIBRARY', style: AppTypography.sectionLabel),
            GestureDetector(
              onTap: () => context.push(AppRoutes.workoutLibrary),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'See All',
                      style: TextStyle(
                        color: AppColors.purpleBright,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 11,
                      color: AppColors.purpleBright,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),

        // Quick Start Empty Workout & Create Custom Routine actions
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  context.push(
                    AppRoutes.workoutSession,
                    extra: {
                      'workoutTitle': 'Quick Workout',
                      'exercises': const <WorkoutExercise>[],
                    },
                  );
                },
                icon: const Icon(Icons.play_arrow_rounded, size: 18),
                label: const Text(
                  'Start Empty',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.purpleBright,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => CreateRoutineSheet.show(context),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text(
                  'Create Routine',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.purpleBright,
                  side: const BorderSide(color: AppColors.purpleBright),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),

        ValueListenableBuilder<List<WorkoutProgram>>(
          valueListenable: CustomRoutineService.customRoutinesNotifier,
          builder: (context, routines, _) {
            if (routines.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.md),
                Text('MY ROUTINES', style: AppTypography.sectionLabel),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 295,
                  child: ListView.separated(
                    clipBehavior: Clip.none,
                    scrollDirection: Axis.horizontal,
                    itemCount: routines.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 16),
                    itemBuilder: (context, index) {
                      final routine = routines[index];
                      return WorkoutLibraryCard(
                        program: routine,
                        onTap: () {
                          context.push(AppRoutes.workoutDetails, extra: routine);
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),

        const SizedBox(height: AppSpacing.md),

        SizedBox(
          height: 295,
          child: ListView.separated(
            clipBehavior: Clip.none,
            scrollDirection: Axis.horizontal,
            itemBuilder: (context, index) {
              final program = programs[index];
              return WorkoutLibraryCard(
                program: program,
                onTap: () {
                  context.push(AppRoutes.workoutDetails, extra: program);
                },
              );
            },
            separatorBuilder: (_, _) {
              return const SizedBox(width: 16);
            },
            itemCount: programs.length,
          ),
        ),
      ],
    );
  }
}
