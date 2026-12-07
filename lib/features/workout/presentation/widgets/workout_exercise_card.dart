import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/workout/models/exercise_progression.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/exercise_detail_modal.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/exercise_progression_modal.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/progressive_overload_badge.dart';
import 'package:fitnessapp/features/workout/services/progressive_overload_service.dart';
import 'package:fitnessapp/features/workout/services/workout_library_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hugeicons/hugeicons.dart';

class WorkoutExerciseCard extends StatelessWidget {
  final String title;
  final String image;
  final WorkoutExercise? exercise;
  final bool isCoachAssigned;
  final bool preferExerciseTargets;
  final VoidCallback? onDelete;

  const WorkoutExerciseCard({
    super.key,
    required this.title,
    required this.image,
    this.exercise,
    this.isCoachAssigned = false,
    this.preferExerciseTargets = false,
    this.onDelete,
  });

  WorkoutExercise _resolveExercise() {
    if (exercise != null) return exercise!;
    return WorkoutLibraryService.allExercises.firstWhere(
      (e) => e.title.toLowerCase() == title.toLowerCase(),
      orElse: () => WorkoutExercise(
        title: title,
        image: image,
        reps: '12 Reps',
        sets: 'Set 1/3',
        recommendedWeight: '20 kg Recommended',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolvedExercise = _resolveExercise();
    final weightNum = double.tryParse(resolvedExercise.recommendedWeight
        .replaceAll(RegExp(r'[^0-9.]'), ''));

    return ValueListenableBuilder<Map<String, ExerciseProgression>>(
      valueListenable: ProgressiveOverloadService.progressionsNotifier,
      builder: (context, _, _) {
        final effectiveCoachAssigned = isCoachAssigned || resolvedExercise.category == 'Coach Prescribed';
        final rawSetsInit = resolvedExercise.sets
            .replaceAll(RegExp(r'[^0-9/]'), '')
            .split('/')
            .last
            .trim();
        final parsedSetsInit = int.tryParse(rawSetsInit) ?? 3;
        final rawRepsInit = resolvedExercise.reps
            .replaceAll(RegExp(r'[^0-9]'), '')
            .trim();
        final parsedRepsInit = int.tryParse(rawRepsInit) ?? 10;

        final progression = ProgressiveOverloadService.getProgression(
          title,
          targetWeight: weightNum,
          targetReps: parsedRepsInit,
          targetSets: parsedSetsInit,
          preferExisting: !effectiveCoachAssigned,
        );

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => ExerciseDetailModal.show(
              context,
              resolvedExercise,
              isCoachAssigned: isCoachAssigned || resolvedExercise.category == 'Coach Prescribed',
            ),
            borderRadius: BorderRadius.circular(AppRadii.xl),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.xl),
                color: AppColors.white,
                border: Border.all(color: const Color(0x0F000000)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (isCoachAssigned || resolvedExercise.category == 'Coach Prescribed') ...[
                            Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5F3FF),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: const Color(0xFFDDD6FE),
                                  width: 0.8,
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.verified_rounded,
                                    size: 11,
                                    color: Color(0xFF7C3AED),
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'COACH ASSIGNED',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF7C3AED),
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  title,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: "ClashDisplay",
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              if (onDelete != null) ...[
                                InkWell(
                                  onTap: onDelete,
                                  borderRadius: BorderRadius.circular(12),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(
                                      Icons.delete_outline_rounded,
                                      size: 18,
                                      color: Color(0xFFEF4444),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                              ],
                              const HugeIcon(
                                icon: HugeIcons.strokeRoundedInformationCircle,
                                size: 18,
                                color: AppColors.purpleBright,
                              ),
                            ],
                          ),
                          if (progression.hasProgression) ...[
                            const SizedBox(height: 6),
                            ProgressiveOverloadBadge(
                              progression: progression,
                              compact: true,
                              onTap: () {
                                if (isCoachAssigned || resolvedExercise.category == 'Coach Prescribed') {
                                  ExerciseDetailModal.show(
                                    context,
                                    resolvedExercise,
                                    isCoachAssigned: true,
                                  );
                                } else {
                                  ExerciseProgressionModal.show(context, title);
                                }
                              },
                            ),
                          ],
                          const SizedBox(height: AppSpacing.md),
                          Builder(
                            builder: (context) {
                              final hasLoggedSession = !preferExerciseTargets &&
                                  progression.history.isNotEmpty;
                              final hasUserOverride = !preferExerciseTargets &&
                                  (hasLoggedSession ||
                                      (!effectiveCoachAssigned &&
                                          ProgressiveOverloadService.hasCustomTarget(title)));

                              final rawSets = resolvedExercise.sets
                                  .replaceAll(RegExp(r'[^0-9/]'), '')
                                  .split('/')
                                  .last
                                  .trim();
                              final setsSuffix = hasUserOverride && progression.currentSets > 0
                                  ? '${progression.currentSets}'
                                  : (rawSets.isNotEmpty ? rawSets : '3');

                              final rawReps = resolvedExercise.reps
                                  .replaceAll(RegExp(r'[^0-9]'), '')
                                  .trim();
                              final peakReps = hasLoggedSession
                                  ? progression.highestReps
                                  : progression.currentReps;
                              final repsValue = hasUserOverride && peakReps > 0
                                  ? '$peakReps'
                                  : (rawReps.isNotEmpty
                                      ? rawReps
                                      : '${progression.currentReps}');

                              final isBodyweight = resolvedExercise.recommendedWeight
                                  .toLowerCase()
                                  .contains('bodyweight');
                              final weightNum = double.tryParse(resolvedExercise.recommendedWeight
                                  .replaceAll(RegExp(r'[^0-9.]'), ''));
                              final peakWeight = hasLoggedSession
                                  ? progression.highestWeight
                                  : progression.currentWeight;
                              final String targetValue;
                              final String? targetSuffix;
                              if (hasUserOverride && peakWeight > 0) {
                                targetValue = peakWeight % 1 == 0
                                    ? peakWeight.toInt().toString()
                                    : peakWeight.toStringAsFixed(1);
                                targetSuffix = 'kg';
                              } else if (isBodyweight) {
                                targetValue = 'Bodyweight';
                                targetSuffix = null;
                              } else if (weightNum != null && weightNum > 0) {
                                targetValue = weightNum % 1 == 0
                                    ? weightNum.toInt().toString()
                                    : weightNum.toStringAsFixed(1);
                                targetSuffix = 'kg';
                              } else if (effectiveCoachAssigned &&
                                  CoachStudioService.resolveDefaultWeightForExercise(title) != 'Bodyweight') {
                                targetValue = CoachStudioService.resolveDefaultWeightForExercise(title);
                                targetSuffix = 'kg';
                              } else if (progression.currentWeight > 0) {
                                targetValue = progression.currentWeight.toStringAsFixed(
                                    progression.currentWeight % 1 == 0 ? 0 : 1);
                                targetSuffix = 'kg';
                              } else {
                                targetValue = 'Bodyweight';
                                targetSuffix = null;
                              }

                              return Row(
                                children: [
                                  Expanded(
                                    child: _WorkoutStat(
                                      icon: "assets/icons/dumbbell_small.svg",
                                      label: 'Reps/Set',
                                      value: '$repsValue/',
                                      suffix: setsSuffix,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.lg),
                                  Expanded(
                                    child: _WorkoutStat(
                                      icon: "assets/icons/fire.svg",
                                      label: 'Target',
                                      value: targetValue,
                                      suffix: targetSuffix,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.rotationY(3.14159),
                      child: Image.asset(
                        image,
                        width: 130,
                        height: 120,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Image.asset(
                          'assets/images/workout/exercise_card_image.png',
                          width: 130,
                          height: 120,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WorkoutStat extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  final String? suffix;

  const _WorkoutStat({
    required this.icon,
    required this.label,
    required this.value,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SvgPicture.asset(icon, width: 16, height: 16),
            const SizedBox(width: AppSpacing.xs),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textDarkMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'ClashDisplay',
                  color: AppColors.textPrimary,
                ),
              ),
              if (suffix != null)
                TextSpan(
                  text: ' $suffix',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'ClashDisplay',
                    color: AppColors.textMuted,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
