import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/workout/viewmodels/workout_session_view_model.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class WorkoutSessionActionCard extends StatelessWidget {
  final WorkoutSessionCardType type;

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

  const WorkoutSessionActionCard({
    super.key,
    required this.type,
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
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(width: 1,color: Color(0x1A000000)),
      ),
      child: _buildContent(),
    );
  }

  Widget _buildContent() {
    switch (type) {
      case WorkoutSessionCardType.start:
        return _buildExercise();

      case WorkoutSessionCardType.ongoing:
        return _buildExercise(showProgress: true, pause: true);

      case WorkoutSessionCardType.rest:
        return _buildRest();
    }
  }

  // EXERCISE
  Widget _buildExercise({bool showProgress = false, bool pause = false}) {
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
          _buildRecommendation()
        else
          _ProgressBar(progress: progress ?? 0),

        const SizedBox(height: AppSpacing.xxxl),

        _exerciseActions(pause: pause),
      ],
    );
  }

  Widget _buildRecommendation() {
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
          const HugeIcon(
            //Todo:icon fix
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
              fontFamily: 'ClashDisplay',
            ),
          ),
        ],
      ),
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AppSpacing.lg,
      children: [
        _TextActionButton(text: 'Prv', onTap: onPrevious),

        _PauseButton(onTap: pause ? onPause : onPlay, pause: pause),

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
