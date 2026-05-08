import 'package:fitnessapp/core/theme/app_colors.dart';
import 'package:fitnessapp/core/widgets/app_progress_bar.dart';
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
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // Icon(icon, size: 14, color: AppColors.textMuted),
              iconWidget,
              const SizedBox(width: 6),
              Text(
                title.toUpperCase(),
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textMuted,
                  // fontWeight: FontWeight.w500
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          RichText(
            text: TextSpan(
              text: value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
                fontFamily: 'ClashDisplay',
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
            const SizedBox(height: 6),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.greenLight,
                border: Border.all(color: AppColors.greenBorder),
                borderRadius: BorderRadius.circular(12),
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
                  const SizedBox(width: 4),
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
            const SizedBox(height: 16),
            AppProgressBar(progress: progress!),
          ],

          if (footerText != null) ...[
            const SizedBox(height: 4),
            Text(
              'Started at $footerText${unit.toUpperCase()}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
