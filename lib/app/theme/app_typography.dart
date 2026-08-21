import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTypography {
  //  Section / Label styles

  static const labelSmall = TextStyle(fontSize: 10, color: AppColors.textMuted);

  static const sectionLabel = TextStyle(
    fontSize: 12,
    color: AppColors.textSecondary,
  );

  static const captionDark = TextStyle(
    fontSize: 12,
    color: AppColors.textDarkMuted,
  );

  static const caption = TextStyle(
    fontSize: 12,
    color: AppColors.textSecondary,
  );

  static const bodySmall = TextStyle(
    fontSize: 14,
    color: AppColors.textDarkMuted,
  );

  static const bodyMedium = TextStyle(
    fontSize: 16,
    color: AppColors.textPrimary,
  );

  //  Title styles

  static const titleSmall = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    fontFamily: 'ClashDisplay',
  );

  static const titleMedium = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  //  Display / Stat styles

  static const displayValue = TextStyle(
    fontSize: 24,
    fontFamily: 'ClashDisplay',
    color: AppColors.textPrimary,
  );

  static const unitLabel = TextStyle(
    fontSize: 14,
    fontFamily: 'ClashDisplay',
    color: AppColors.textSecondary,
  );
}
