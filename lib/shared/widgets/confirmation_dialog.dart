import 'dart:ui';

import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ConfirmationDialog extends StatelessWidget {
  final String imagePath;
  final String title;
  final String description;
  final String primaryButtonText;
  final String secondaryButtonText;
  final VoidCallback onPrimary;
  final VoidCallback onSecondary;
  final Widget? content;

  const ConfirmationDialog({
    super.key,
    required this.imagePath,
    required this.title,
    required this.description,
    required this.primaryButtonText,
    required this.secondaryButtonText,
    required this.onPrimary,
    required this.onSecondary,
    this.content,
  });

  static Future<void> show({
    required BuildContext context,
    required String imagePath,
    required String title,
    required String description,
    required String primaryButtonText,
    required String secondaryButtonText,
    required VoidCallback onPrimary,
    required VoidCallback onSecondary,
    Widget? content,
  }) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: title,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, animation, secondaryAnimation) {
        return ConfirmationDialog(
          imagePath: imagePath,
          title: title,
          description: description,
          primaryButtonText: primaryButtonText,
          secondaryButtonText: secondaryButtonText,
          content: content,
          onPrimary: () {
            context.pop();
            onPrimary();
          },
          onSecondary: () {
            context.pop();
            onSecondary();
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
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(color: Colors.black.withValues(alpha: 0.35)),
            ),
          ),

          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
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
                      children: [
                        const SizedBox(height: 45),

                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'ClashDisplay',
                            color: AppColors.textPrimary,
                          ),
                        ),

                        const SizedBox(height: AppSpacing.sm),

                        Text(
                          description,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            height: 1.0,
                            color: AppColors.textSecondary,
                          ),
                        ),

                        const SizedBox(height: AppSpacing.xxl),
                        if (content != null) ...[
                          content!,
                          const SizedBox(height: AppSpacing.xxl),
                        ],

                        SizedBox(
                          width: double.infinity,
                          child: ProActionButton(
                            text: primaryButtonText,
                            fontSize: 16,
                            radius: AppRadii.lg,
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.md,
                              horizontal: AppSpacing.xxl,
                            ),
                            onTap: onPrimary,
                          ),
                        ),

                        const SizedBox(height: AppSpacing.md),

                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: onSecondary,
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
                            child: Text(
                              secondaryButtonText,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Positioned(
                    top: 0,
                    child: Image.asset(
                      imagePath,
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
