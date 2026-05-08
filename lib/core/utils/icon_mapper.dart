import 'package:fitnessapp/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class IconMapper {
  static Widget inbodyIcon(int index) {
    switch (index) {
      case 0:
        return const HugeIcon(
          icon: HugeIcons.strokeRoundedFire,
          size: 14,
          color: AppColors.textMuted,
          strokeWidth: 1.5,
        );

      case 1:
        return const HugeIcon(
          icon: HugeIcons.strokeRoundedBodyPartMuscle,
          size: 14,
          color: AppColors.textMuted,
          strokeWidth: 1.5,
        );

      case 2:
        return const HugeIcon(
          icon: HugeIcons.strokeRoundedRainDrop,
          size: 14,
          color: AppColors.textMuted,
          strokeWidth: 1.5,
        );

      case 3:
        return const HugeIcon(
          icon: HugeIcons.strokeRoundedBone01,
          size: 14,
          color: AppColors.textMuted,
          strokeWidth: 1.5,
        );

      default:
        return const SizedBox();
    }
  }
}
