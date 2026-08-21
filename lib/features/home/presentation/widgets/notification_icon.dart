import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class NotificationIcon extends StatelessWidget {
  final bool hasNotification;
  const NotificationIcon({super.key, this.hasNotification = true});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
          ),
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedNotification01,
            size: 24.0,
            color: AppColors.textPrimary,
            strokeWidth: 1.5,
          ),
        ),
        if (hasNotification)
          Positioned(
            top: -2,
            right: 0,
            child: Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: AppColors.notificationDot,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }
}
