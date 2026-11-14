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
  final bool? isTrendingUp; // true = increasing arrow (TradeUp), false = depreciating arrow (TradeDown)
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
    this.isTrendingUp,
    this.progress,
    this.footerText,
  });

  String _formatFooter(String text, String u) {
    final cleanText = text.trim();
    final cleanUnit = u.trim().toUpperCase();
    if (cleanText.toUpperCase().endsWith(cleanUnit) || cleanText.endsWith('%')) {
      return cleanText;
    }
    return '$cleanText$cleanUnit';
  }

  @override
  Widget build(BuildContext context) {
    final isGood = isPositive ?? true;
    final trendingUp = isTrendingUp ?? isGood;

    final badgeBg = isGood ? AppColors.greenLight : const Color(0xFFFEF2F2);
    final badgeBorder = isGood ? AppColors.greenBorder : const Color(0xFFFECACA);
    final badgeColor = isGood ? AppColors.successGreen : const Color(0xFFDC2626);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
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
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.smd,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: badgeBg,
                border: Border.all(color: badgeBorder),
                borderRadius: BorderRadius.circular(AppRadii.md),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  HugeIcon(
                    icon: trendingUp
                        ? HugeIcons.strokeRoundedTradeUp
                        : HugeIcons.strokeRoundedTradeDown,
                    size: 14,
                    color: badgeColor,
                    strokeWidth: 1.5,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    "$changeValue${unit.toUpperCase()}",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: badgeColor,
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
              'Started at ${_formatFooter(footerText!, unit)}',
              style: AppTypography.caption,
            ),
          ],
        ],
      ),
    );
  }
}
