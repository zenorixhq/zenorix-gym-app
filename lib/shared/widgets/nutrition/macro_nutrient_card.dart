import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/shared/widgets/app_progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MacroNutrientCard extends StatelessWidget {
  final String title;
  final String currentValue;
  final String totalValue;
  final double progress;
  final Color color;
  final String icon;

  const MacroNutrientCard({
    super.key,
    required this.title,
    required this.currentValue,
    required this.totalValue,
    required this.progress,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SvgPicture.asset(icon, width: 12, height: 12),
            SizedBox(width: AppSpacing.xs),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textDarkMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.xs),

        AppProgressBar(progress: progress, progressColor: color),
        const SizedBox(height: AppSpacing.xs),

        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: '$currentValue/',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                  fontFamily: 'ClashDisplay',
                ),
              ),

              TextSpan(
                text: totalValue,
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,

                  fontFamily: 'ClashDisplay',
                ),
              ),
              TextSpan(
                text: ' G',
                style: TextStyle(
                  fontSize: 8,
                  color: AppColors.textMuted,
                  fontFamily: 'ClashDisplay',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
