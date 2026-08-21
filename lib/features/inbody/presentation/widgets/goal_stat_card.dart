import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/shared/widgets/app_progress_bar.dart';
import 'package:fitnessapp/shared/widgets/icon_text_badge.dart';
import 'package:flutter/material.dart';

class GoalStatCard extends StatelessWidget {
  final String title;

  final String value;
  final String unit;

  final String footerText;

  final double progress;

  final String badgeText;

  const GoalStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.unit,
    required this.footerText,
    required this.progress,
    required this.badgeText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: AppSpacing.lg),
      decoration: BoxDecoration(color: AppColors.white),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: AppTypography.captionDark,
          ),

          const SizedBox(height: AppSpacing.xs),

          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              RichText(
                text: TextSpan(
                  text: value,
                  style: AppTypography.displayValue,

                  children: [
                    TextSpan(
                      text: ' ${unit.toUpperCase()}',
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textPrimary,
                        fontFamily: 'ClashDisplay',
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              IconTextBadge(
                text: badgeText,
                backgroundColor: AppColors.pinkLight,
                borderColor: AppColors.pinkBorder,
                textColor: AppColors.pinkPrimary,
                iconColor: AppColors.pinkPrimary,
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.xs),
          AppProgressBar(progress: progress, progressColor: AppColors.progressBlue),
          const SizedBox(height: AppSpacing.xs),

          Text(
            footerText,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.successGreen,
            ),
          ),
        ],
      ),
    );
  }
}
