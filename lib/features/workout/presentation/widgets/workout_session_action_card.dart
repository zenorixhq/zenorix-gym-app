import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/workout/models/exercise_progression.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/exercise_progression_modal.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/progressive_overload_badge.dart';
import 'package:fitnessapp/features/workout/services/progressive_overload_service.dart';
import 'package:fitnessapp/features/workout/viewmodels/workout_session_view_model.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hugeicons/hugeicons.dart';

class WorkoutSessionActionCard extends StatelessWidget {
  final WorkoutSessionCardType type;
  final String? exerciseTitle;

  final String? setText;
  final String? repsText;
  final String? recommendedText;

  final String? restTime;
  final String? exerciseTime;

  final double? progress;

  final VoidCallback? onPrevious;
  final VoidCallback? onPlay;
  final VoidCallback? onPause;
  final VoidCallback? onNext;

  final VoidCallback? onAddTime;
  final VoidCallback? onSkip;
  final VoidCallback? onAddSet;
  final double? targetWeightKg;
  final ValueChanged<double>? onAdjustWeight;

  const WorkoutSessionActionCard({
    super.key,
    required this.type,
    this.exerciseTitle,
    this.setText,
    this.repsText,
    this.recommendedText,
    this.restTime,
    this.exerciseTime,
    this.progress,
    this.onPrevious,
    this.onPlay,
    this.onPause,
    this.onNext,
    this.onAddTime,
    this.onSkip,
    this.onAddSet,
    this.targetWeightKg,
    this.onAdjustWeight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(width: 1, color: const Color(0x1A000000)),
      ),
      child: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    switch (type) {
      case WorkoutSessionCardType.start:
        return _buildExercise(context);

      case WorkoutSessionCardType.ongoing:
        return _buildExercise(context, showProgress: true, pause: true);

      case WorkoutSessionCardType.rest:
        return _buildRest();
    }
  }

  // EXERCISE
  Widget _buildExercise(BuildContext context,
      {bool showProgress = false, bool pause = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          setText?.toUpperCase() ?? '',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0x80000000),
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        Text(
          showProgress ? exerciseTime ?? '00:00' : repsText ?? '',
          style: const TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w500,
            fontFamily: 'ClashDisplay',
            color: Colors.black,
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        if (!showProgress)
          _buildRecommendation(context)
        else ...[
          _ProgressBar(progress: progress ?? 0),
          if (exerciseTitle != null) ...[
            const SizedBox(height: AppSpacing.md),
            _buildCompactTargetPill(context),
          ],
        ],

        const SizedBox(height: AppSpacing.xxxl),

        _exerciseActions(pause: pause),
      ],
    );
  }

  Widget _buildCompactTargetPill(BuildContext context) {
    return ValueListenableBuilder<Map<String, ExerciseProgression>>(
      valueListenable: ProgressiveOverloadService.progressionsNotifier,
      builder: (context, _, _) {
        final progression =
            ProgressiveOverloadService.getProgression(exerciseTitle!);
        final activeWeight = targetWeightKg ?? progression.currentWeight;
        final weightStr = activeWeight % 1 == 0
            ? activeWeight.toStringAsFixed(0)
            : activeWeight.toStringAsFixed(1);

        return InkWell(
          onTap: () => ExerciseProgressionModal.show(context, exerciseTitle!),
          borderRadius: BorderRadius.circular(AppRadii.full),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F3FF),
              borderRadius: BorderRadius.circular(AppRadii.full),
              border: Border.all(color: const Color(0xFFDDD6FE)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Target: $weightStr kg',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF591D87),
                    fontFamily: 'ClashDisplay',
                  ),
                ),
                const SizedBox(width: 6),
                ProgressiveOverloadBadge(
                  progression: progression,
                  compact: true,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecommendation(BuildContext context) {
    if (exerciseTitle == null) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.full),
          color: const Color(0xFF591D87),
        ),
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.smd,
          horizontal: AppSpacing.lg,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset("assets/icons/dumbbell_medium.svg"),
            const SizedBox(width: 8),
            Text(
              recommendedText ?? '',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: Color(0xFFE5E2E1),
                fontFamily: 'ClashDisplay',
              ),
            ),
          ],
        ),
      );
    }

    return ValueListenableBuilder<Map<String, ExerciseProgression>>(
      valueListenable: ProgressiveOverloadService.progressionsNotifier,
      builder: (context, _, _) {
        final progression =
            ProgressiveOverloadService.getProgression(exerciseTitle!);
        final activeWeight = targetWeightKg ?? progression.currentWeight;
        final weightStr = activeWeight % 1 == 0
            ? activeWeight.toStringAsFixed(0)
            : activeWeight.toStringAsFixed(1);

        return Column(
          children: [
            InkWell(
              onTap: () =>
                  ExerciseProgressionModal.show(context, exerciseTitle!),
              borderRadius: BorderRadius.circular(AppRadii.full),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadii.full),
                  color: const Color(0xFF591D87),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF591D87).withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 14,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      "assets/icons/dumbbell_medium.svg",
                      width: 18,
                      height: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Target: $weightStr kg',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFE5E2E1),
                        fontFamily: 'ClashDisplay',
                      ),
                    ),
                    if (progression.hasProgression) ...[
                      const SizedBox(width: 8),
                      ProgressiveOverloadBadge(
                        progression: progression,
                        compact: true,
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 14,
                        color: Color(0xFFA78BFA),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            // Quick micro-increments: -2.5 kg | +2.5 kg
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _MicroPlateChip(
                  label: '-2.5 kg',
                  onTap: () {
                    if (onAdjustWeight != null) {
                      onAdjustWeight!(-2.5);
                    } else {
                      ProgressiveOverloadService.updateWeight(
                        exerciseTitle!,
                        (activeWeight - 2.5).clamp(2.5, 300.0),
                      );
                    }
                  },
                ),
                const SizedBox(width: 8),
                _MicroPlateChip(
                  label: '+2.5 kg',
                  isPositive: true,
                  onTap: () {
                    if (onAdjustWeight != null) {
                      onAdjustWeight!(2.5);
                    } else {
                      ProgressiveOverloadService.updateWeight(
                        exerciseTitle!,
                        (activeWeight + 2.5).clamp(2.5, 300.0),
                      );
                    }
                  },
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  // REST
  Widget _buildRest() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text(
          'Rest',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),

        const SizedBox(height: AppSpacing.sm),

        Text(
          restTime ?? '00:00',
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w600,
            fontFamily: 'ClashDisplay',
            color: AppColors.textPrimary,
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        _ProgressBar(progress: progress ?? 0),

        const SizedBox(height: AppSpacing.xxl),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _ActionButton(text: '+20s', onTap: onAddTime),

            const SizedBox(width: AppSpacing.md),

            ProActionButton(
              text: 'Skip',
              onTap: onSkip ?? () {},
              fontSize: 16,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xxl,
                vertical: AppSpacing.smd,
              ),
              radius: AppRadii.sm,
            ),
          ],
        ),
      ],
    );
  }

  // ACTIONS
  Widget _exerciseActions({required bool pause}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: AppSpacing.lg,
          children: [
            _TextActionButton(text: 'Prv', onTap: onPrevious),
            _PauseButton(onTap: pause ? onPause : onPlay, pause: pause),
            _TextActionButton(text: 'Next', onTap: onNext),
          ],
        ),
        if (onAddSet != null) ...[
          const SizedBox(height: 14),
          InkWell(
            onTap: onAddSet,
            borderRadius: BorderRadius.circular(AppRadii.full),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF3E8FF),
                borderRadius: BorderRadius.circular(AppRadii.full),
                border: Border.all(color: const Color(0xFFD8B4FE)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.add_circle_outline_rounded,
                    size: 15,
                    color: Color(0xFF6B21A8),
                  ),
                  SizedBox(width: 5),
                  Text(
                    '+ Extra Set',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6B21A8),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final double progress;

  const _ProgressBar({required this.progress});

  @override
  Widget build(BuildContext context) {
    return LinearProgressIndicator(
      value: progress.clamp(0.0, 1.0),
      minHeight: 2,
      borderRadius: BorderRadius.circular(AppRadii.full),
      backgroundColor: const Color(0xFFD9D9D9),
      valueColor: const AlwaysStoppedAnimation(Color(0xFF303030)),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;

  const _ActionButton({required this.text, this.onTap});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.smd,
          horizontal: AppSpacing.xxl,
        ),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        side: const BorderSide(color: Color(0xFF8E5BBF), width: 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Color(0xFF371154),
        ),
      ),
    );
  }
}

class _TextActionButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;

  const _TextActionButton({required this.text, this.onTap});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          fontFamily: 'ClashDisplay',
          color: Color(0xCC000000),
        ),
      ),
    );
  }
}

class _PauseButton extends StatelessWidget {
  final VoidCallback? onTap;
  final bool pause;

  const _PauseButton({required this.onTap, required this.pause});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF371154),
      borderRadius: BorderRadius.circular(AppRadii.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        child: SizedBox(
          width: 56,
          height: 56,
          child: Center(
            child: HugeIcon(
              icon: pause
                  ? HugeIcons.strokeRoundedPause
                  : HugeIcons.strokeRoundedPlay,
              size: 22,
              color: AppColors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _MicroPlateChip extends StatelessWidget {
  final String label;
  final bool isPositive;
  final VoidCallback onTap;

  const _MicroPlateChip({
    required this.label,
    this.isPositive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.full),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isPositive ? const Color(0xFFECFDF5) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(AppRadii.full),
          border: Border.all(
            color: isPositive
                ? const Color(0xFFA7F3D0)
                : const Color(0xFFE2E8F0),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            fontFamily: 'ClashDisplay',
            color: isPositive
                ? const Color(0xFF059669)
                : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }
}

