import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/shared/widgets/app_progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class InbodyCard extends StatelessWidget {
  final String title;
  final Widget iconWidget;
  final String value;
  final String unit;

  final String? changeValue;
  final bool? isPositive;
  final double? progress; // 0 to 1
  final String? footerText;

  const InbodyCard({
    super.key,
    required this.title,
    required this.iconWidget,
    required this.value,
    required this.unit,

    this.changeValue,
    this.isPositive,
    this.progress,
    this.footerText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // Icon(icon, size: 14, color: AppColors.textMuted),
              iconWidget,
              const SizedBox(width: AppSpacing.sm),
              Text(
                title.toUpperCase(),
                style: AppTypography.labelSmall,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          RichText(
            text: TextSpan(
              text: value,
              style: AppTypography.displayValue.copyWith(
                fontWeight: FontWeight.w500,
              ),
              children: [
                TextSpan(
                  text: " $unit".toUpperCase(),
                  style: const TextStyle(
                    fontSize: 18,
                    color: AppColors.textPrimary,
                    fontFamily: 'ClashDisplay',
                  ),
                ),
              ],
            ),
          ),

          if (changeValue != null) ...[
            const SizedBox(height: AppSpacing.sm),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.smd, vertical: AppSpacing.xs),
              decoration: BoxDecoration(
                color: AppColors.greenLight,
                border: Border.all(color: AppColors.greenBorder),
                borderRadius: BorderRadius.circular(AppRadii.md),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  HugeIcon(
                    icon: (isPositive ?? true)
                        ? HugeIcons.strokeRoundedTradeUp
                        : HugeIcons.strokeRoundedTradeDown,
                    size: 14,
                    color: (isPositive ?? true)
                        ? AppColors.successGreen
                        : Colors.red,
                    strokeWidth: 1.5,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    "$changeValue${unit.toUpperCase()}",
                    style: TextStyle(
                      fontSize: 12,
                      color: (isPositive ?? true)
                          ? AppColors.successGreen
                          : Colors.red,
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (progress != null) ...[
            const SizedBox(height: AppSpacing.lg),
            AppProgressBar(progress: progress!),
          ],

          if (footerText != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Started at $footerText${unit.toUpperCase()}',
              style: AppTypography.caption,
            ),
          ],
        ],
      ),
    );
  }
}
