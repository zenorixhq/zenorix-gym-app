import 'package:fitnessapp/core/theme/app_colors.dart';
import 'package:fitnessapp/core/widgets/app_progress_bar.dart';
import 'package:fitnessapp/core/widgets/icon_text_badge.dart';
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

      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 16),
      decoration: BoxDecoration(color: AppColors.white),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textDarkMuted,
            ),
          ),

          const SizedBox(height: 4),

          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              RichText(
                text: TextSpan(
                  text: value,
                  style: const TextStyle(
                    fontSize: 24,
                    color: AppColors.textPrimary,
                    fontFamily: 'ClashDisplay',
                  ),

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

                // icon: Icons.ads_click_rounded,
                backgroundColor: AppColors.pinkLight,
                borderColor: AppColors.pinkBorder,
                contentColor: AppColors.pinkPrimary,
              ),
            ],
          ),

          const SizedBox(height: 4),
          AppProgressBar(progress: progress, progressColor: Color(0xFF60A5FA)),
          const SizedBox(height: 4),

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
