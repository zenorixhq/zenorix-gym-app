import 'dart:ui';

import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ProgressLoggedToast extends StatelessWidget {
  const ProgressLoggedToast({super.key});

  static Future<void> show({required BuildContext context}) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Progress logged',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, animation, secondaryAnimation) {
        Future.delayed(const Duration(seconds: 1), () {
          if (context.mounted) {
            context.pop();
          }
        });
        return const ProgressLoggedToast();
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
          // Background blur
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(color: Colors.black.withValues(alpha: 0.35)),
            ),
          ),

          // Card
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 33),
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    decoration: BoxDecoration(
                      color: const Color(0xE5FFFFFF),
                      borderRadius: BorderRadius.circular(AppRadii.xl),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Space for overlapping image
                        const SizedBox(height: 50),

                        const Text(
                          'Progress Logged',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'ClashDisplay',
                            color: AppColors.textPrimary,
                          ),
                        ),

                        const SizedBox(height: AppSpacing.sm),

                        const Text(
                          "Your workout progress has been saved successfully.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textSecondary,
                          ),
                        ),

                        const SizedBox(height: AppSpacing.xxl),

                        // Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Color(0xFF8E5BBF),
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(AppRadii.xl),
                          ),
                          child: const Text(
                            'Chest Workout  .  42min',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF703D91),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Top image
                  Positioned(
                    top: 0,
                    child: Image.asset(
                      'assets/images/workout/star_button.png',
                      width: 92,
                      height: 100,
                      fit: BoxFit.contain,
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
