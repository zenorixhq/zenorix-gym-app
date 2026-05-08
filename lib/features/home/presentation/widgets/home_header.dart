import 'package:fitnessapp/core/theme/app_colors.dart';
import 'package:fitnessapp/features/home/presentation/widgets/notification_icon.dart';
import 'package:flutter/material.dart';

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
        Row(
          children: [
            CircleAvatar(radius: 25, backgroundImage: AssetImage(profileImage)),

            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Good Morning,',
                  style: TextStyle(fontSize: 16, color: AppColors.textPrimary),
                ),
                Text(
                  '$userName 👋',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
        GestureDetector(
          onTap: () {},
          child: NotificationIcon(hasNotification: hasNotification),
        ),
      ],
    );
  }
}
