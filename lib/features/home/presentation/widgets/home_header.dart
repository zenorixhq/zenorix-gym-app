import 'dart:convert';
import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/core/utils/greeting_helper.dart';
import 'package:fitnessapp/features/home/presentation/widgets/notification_icon.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/member_qr_pass_modal.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:fitnessapp/shared/widgets/app_network_image.dart';
import 'package:fitnessapp/shared/widgets/notifications_inbox_sheet.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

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

  Widget _buildAvatar(String source) {
    if (source.startsWith('data:image')) {
      try {
        final commaIdx = source.indexOf(',');
        final base64Str =
            commaIdx != -1 ? source.substring(commaIdx + 1) : source;
        return Image.memory(
          base64Decode(base64Str),
          width: 50,
          height: 50,
          fit: BoxFit.cover,
        );
      } catch (_) {}
    }

    final targetUrl =
        source.isNotEmpty ? source : ProfileImageService.defaultAvatar;
    return AppNetworkImage(
      imageUrl: targetUrl,
      width: 50,
      height: 50,
      fit: BoxFit.cover,
      errorWidget: Image.asset(
        profileImage,
        width: 50,
        height: 50,
        fit: BoxFit.cover,
      ),
    );
  }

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
              ValueListenableBuilder<String>(
                valueListenable: ProfileImageService.avatarNotifier,
                builder: (context, activeAvatar, _) {
                  return Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF7C3AED),
                        width: 1.5,
                      ),
                    ),
                    child: ClipOval(
                      child: _buildAvatar(activeAvatar),
                    ),
                  );
                },
              ),

              const SizedBox(width: AppSpacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(timeOfDayGreeting(), style: AppTypography.bodyMedium),
                  Text('$userName 👋', style: AppTypography.titleMedium),
                ],
              ),
            ],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () => MemberQrPassModal.show(context),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppRadii.full),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0F000000),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                  border: Border.all(color: const Color(0xFFEDE9FE), width: 1.5),
                ),
                child: const Center(
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedQrCode,
                    size: 20.0,
                    color: Color(0xFF7C3AED),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            GestureDetector(
              onTap: () => NotificationsInboxSheet.show(context),
              child: NotificationIcon(hasNotification: hasNotification),
            ),
          ],
        ),
      ],
    );
  }
}
