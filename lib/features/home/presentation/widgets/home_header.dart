import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/home/presentation/widgets/notification_icon.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeHeader extends StatelessWidget {
  final String userName;
  final String profileImage;
  final bool hasNotification;
  const HomeHeader({
    super.key,
    required this.userName,
    required this.profileImage,
    required this.hasNotification,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () {
            context.push(AppRoutes.profile);
          },
          child: Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundImage: AssetImage(profileImage),
              ),

              const SizedBox(width: AppSpacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Good Morning,', style: AppTypography.bodyMedium),
                  Text('$userName 👋', style: AppTypography.titleMedium),
                ],
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () {},
          child: NotificationIcon(hasNotification: hasNotification),
        ),
      ],
    );
  }
}
