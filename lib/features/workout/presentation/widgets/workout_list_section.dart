import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_exercise_card.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class WorkoutListSection extends StatelessWidget {
  final List<WorkoutExercise> exercises;
  final String title;
  final bool isCoachAssigned;
  final bool preferExerciseTargets;
  final ValueChanged<int>? onDelete;
  final VoidCallback? onStart;
  final VoidCallback? onLogProgress;
  final String? startButtonText;
  final bool isCompletedToday;

  const WorkoutListSection({
    super.key,
    required this.exercises,
    this.title = "WORKOUT FLOW",
    this.isCoachAssigned = false,
    this.preferExerciseTargets = false,
    this.onDelete,
    this.onStart,
    this.onLogProgress,
    this.startButtonText,
    this.isCompletedToday = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(title.toUpperCase(), style: AppTypography.sectionLabel),
                  ),
                  if (isCompletedToday) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD1FAE5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle_rounded, size: 12, color: Color(0xFF047857)),
                          SizedBox(width: 3),
                          Text(
                            'Completed',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF047857),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (exercises.isNotEmpty && (onStart != null || onLogProgress != null))
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onLogProgress != null) ...[
                    OutlinedButton.icon(
                      onPressed: onLogProgress,
                      icon: const Icon(Icons.check_circle_outline_rounded, size: 14, color: Color(0xFF10B981)),
                      label: const Text(
                        'Log Done',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF047857)),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF10B981)),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (onStart != null)
                    ElevatedButton.icon(
                      onPressed: onStart,
                      icon: const Icon(Icons.play_arrow_rounded, size: 15),
                      label: Text(
                        startButtonText ?? 'Start Plan',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, fontFamily: 'ClashDisplay'),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7039C9),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        elevation: 0,
                      ),
                    ),
                ],
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (exercises.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppRadii.xl),
              border: Border.all(color: AppColors.divider, width: 1),
            ),
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF3E8FF),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: HugeIcon(
                      icon: HugeIcons.strokeRoundedCalendar03,
                      size: 22,
                      color: Color(0xFF7C3AED),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                const Text(
                  'No Upcoming Plans Scheduled',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'ClashDisplay',
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  'Your coach-assigned workout plans will appear here once scheduled.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: exercises.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.lg),
            itemBuilder: (context, index) {
              final ex = exercises[index];
              final effectiveCoach = isCoachAssigned && ex.category == 'Coach Prescribed';
              return WorkoutExerciseCard(
                title: ex.title,
                image: ex.image,
                exercise: ex,
                isCoachAssigned: effectiveCoach,
                preferExerciseTargets: preferExerciseTargets,
                onDelete: onDelete != null ? () => onDelete!(index) : null,
              );
            },
          ),
      ],
    );
  }
}
