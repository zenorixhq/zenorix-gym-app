import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

enum WorkoutSessionCardType { exercise, exerciseWithProgress, rest }

class WorkoutSessionActionCard extends StatelessWidget {
  final WorkoutSessionCardType type;

  // Exercise
  final String? setText;
  final String? repsText;
  final String? recommendedText;

  // Rest
  final String? restTime;

  // Progress
  final double? progress;

  // Actions
  final VoidCallback? onPrevious;
  final VoidCallback? onPause;
  final VoidCallback? onNext;
  final VoidCallback? onAddTime;
  final VoidCallback? onSkip;

  const WorkoutSessionActionCard({
    super.key,
    required this.type,
    this.setText,
    this.repsText,
    this.recommendedText,
    this.restTime,
    this.progress,
    this.onPrevious,
    this.onPause,
    this.onNext,
    this.onAddTime,
    this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.xl),
      ),
      child: _buildContent(),
    );
  }

  Widget _buildContent() {
    switch (type) {
      case WorkoutSessionCardType.exercise:
        return _buildExercise();

      case WorkoutSessionCardType.exerciseWithProgress:
        return _buildExercise(showProgress: true);

      case WorkoutSessionCardType.rest:
        return _buildRest();
    }
  }

  Widget _buildExercise({bool showProgress = false}) {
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
          repsText ?? '',
          style: const TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w500,
            fontFamily: 'ClashDisplay',
            color: Colors.black,
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.full),
            color: Color(0xFF591D87),
          ),
          padding: EdgeInsets.symmetric(
            vertical: AppSpacing.smd,
            horizontal: AppRadii.lg,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              const HugeIcon(
                icon: HugeIcons.strokeRoundedDumbbell01,
                size: 22,
                color: AppColors.white,
              ),
              const SizedBox(width: 8),
              Text(
                recommendedText ?? '',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFFE5E2E1),
                  fontFamily: "ClashDisplay"
                ),
              ),
            ],
          ),
        ),

        if (showProgress) ...[
          const SizedBox(height: AppSpacing.lg),
          _ProgressBar(progress: progress ?? 0),
        ],

        const SizedBox(height: AppSpacing.xxxl),

        _exerciseActions(),
      ],
    );
  }

  Widget _buildRest() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
          restTime ?? '00:30',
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
          children: [
            Expanded(
              child: _ActionButton(text: '+20s', onTap: onAddTime),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _ActionButton(text: 'Skip', onTap: onSkip),
            ),
          ],
        ),
      ],
    );
  }

  Widget _exerciseActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      // mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.lg,
      children: [
        _TextActionButton(text: 'Prv', onTap: onPrevious),

        _PauseButton(onTap: onPause),

        _TextActionButton(text: 'Next', onTap: onNext),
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
      minHeight: 6,
      borderRadius: BorderRadius.circular(AppRadii.full),
      backgroundColor: const Color(0x33000000),
      valueColor: const AlwaysStoppedAnimation(AppColors.pinkDark),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;

  const _ActionButton({required this.text, this.onTap});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(onPressed: onTap, child: Text(text));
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

  const _PauseButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF371154),
      borderRadius: BorderRadius.circular(AppRadii.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        child: const SizedBox(
          width: 56,
          height: 56,

          child: Center(
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedPause,
              size: 22,
              color: AppColors.white,
            ),
          ),
        ),
      ),
    );
  }
}
