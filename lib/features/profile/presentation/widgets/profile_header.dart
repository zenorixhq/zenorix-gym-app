import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/shared/widgets/app_network_image.dart';
import 'package:flutter/material.dart';

class ProfileHeader extends StatelessWidget {
  final String? imageUrl;
  final String name;
  final String email;
  final String phone;

  final bool showEditButton;
  final String badgeText;
  final IconData badgeIcon;
  final Color? badgeBgColor;
  final Color? badgeTextColor;
  final Color? badgeIconColor;

  const ProfileHeader({
    super.key,
    this.imageUrl,
    required this.name,
    required this.email,
    required this.phone,
    this.showEditButton = true,
    this.badgeText = 'Active Member',
    this.badgeIcon = Icons.circle,
    this.badgeBgColor,
    this.badgeTextColor,
    this.badgeIconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.xl),
      ),
      child: Center(
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                ClipOval(
                  child: AppNetworkImage(
                    imageUrl: imageUrl,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                  ),
                ),
                if (showEditButton)
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Color(0xFF7C3AED),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.edit,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: AppSpacing.xs),

            Text(
              name,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                fontFamily: "ClashDisplay",
                color: Color(0xFF0F172A),
              ),
            ),

            const SizedBox(height: AppSpacing.xs),

            Text(
              '$email • $phone',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF64748B),
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: badgeBgColor ?? const Color(0xFFF5E8FF),
                borderRadius: BorderRadius.circular(AppRadii.full),
              ),
              child: Row(
                spacing: AppSpacing.sm,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    badgeIcon,
                    size: 12,
                    color: badgeIconColor ?? (badgeTextColor ?? const Color(0xFF9132DB)),
                  ),
                  Text(
                    badgeText,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: badgeTextColor ?? const Color(0xFF6D28D9),
                      fontFamily: "ClashDisplay",
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
