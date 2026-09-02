import 'dart:ui';

import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LeaveWorkoutDialog extends StatelessWidget {
  final VoidCallback onContinue;
  final VoidCallback onLeave;

  const LeaveWorkoutDialog({
    super.key,
    required this.onContinue,
    required this.onLeave,
  });

  static Future<void> show({
    required BuildContext context,
    required VoidCallback onLeave,
  }) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Leave workout',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, animation, secondaryAnimation) {
        return LeaveWorkoutDialog(
          onContinue: () => context.pop(),
          onLeave: () {
            context.pop();
            onLeave();
          },
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          // Background blur + overlay
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(color: Colors.black.withValues(alpha: 0.35)),
            ),
          ),

          // Dialog
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  // Dialog card
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 45),
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    decoration: BoxDecoration(
                      color: const Color(0xE5FFFFFF),
                      borderRadius: BorderRadius.circular(AppRadii.xl),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Space reserved for overlapping image
                        const SizedBox(height: 45),

                        // Title
                        const Text(
                          'Leave Workout?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'ClashDisplay',
                            color: AppColors.textPrimary,
                          ),
                        ),

                        const SizedBox(height: AppSpacing.sm),

                        // Description
                        const Text(
                          'Your current workout is still in progress. '
                          'Are you sure you want to leave?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            height: 1.0,
                            color: AppColors.textSecondary,
                          ),
                        ),

                        const SizedBox(height: AppSpacing.xxl),

                        // Progress
                        _LeaveWorkoutProgress(total: 14, current: 1),

                        const SizedBox(height: AppSpacing.xxl),

                        // Continue
                        SizedBox(
                          width: double.infinity,
                          child: ProActionButton(
                            text: 'Continue Workout',
                            fontSize: 16,
                            radius: AppRadii.lg,
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.md,
                              horizontal: AppSpacing.xxl,
                            ),
                            onTap: onContinue,
                          ),
                        ),

                        const SizedBox(height: AppSpacing.md),

                        // Leave
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: onLeave,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFEFEF),
                              foregroundColor: const Color(0xFF541111),
                              side: const BorderSide(
                                color: Color(0xFFBF5B5B),
                                width: 1,
                              ),
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.md,
                                horizontal: AppSpacing.xxl,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadii.lg,
                                ),
                              ),
                            ),
                            child: const Text(
                              'Leave Workout',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Overlapping image
                  Positioned(
                    top: 0,
                    child: Image.asset(
                      'assets/images/workout/leave_workout.png',
                      width: 100,
                      height: 102,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaveWorkoutProgress extends StatelessWidget {
  final int total;
  final int current;

  const _LeaveWorkoutProgress({required this.total, required this.current});

  @override
  Widget build(BuildContext context) {
    final progress = current / total;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F6),
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PROGRESS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF4C444F),
            ),
          ),

          const SizedBox(height: AppSpacing.xs),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Exercise $current of $total',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'ClashDisplay',
                  color: Color(0xFF191C1E),
                ),
              ),
              Text(
                '${(progress * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'ClashDisplay',
                  color: Color(0xFF8A56AC),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.smd),

          LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            borderRadius: BorderRadius.circular(AppRadii.full),
            backgroundColor: const Color(0xFFE1E2E4),
            valueColor: const AlwaysStoppedAnimation(Color(0xFF8A56AC)),
          ),
        ],
      ),
    );
  }
}
