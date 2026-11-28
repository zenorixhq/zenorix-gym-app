import 'dart:convert';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/core/constants/gym_branches.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/avatar_upload_modal.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/edit_profile_modal.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/kyc_verification_modal.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:fitnessapp/shared/widgets/app_network_image.dart';
import 'package:flutter/material.dart';

class ProfileHeader extends StatelessWidget {
  final String? imageUrl;
  final String name;
  final String email;
  final String phone;
  final String? gymBranch;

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
    this.gymBranch,
    this.showEditButton = true,
    this.badgeText = 'Active Member',
    this.badgeIcon = Icons.circle,
    this.badgeBgColor,
    this.badgeTextColor,
    this.badgeIconColor,
  });

  Widget _buildAvatar(String currentSource) {
    if (currentSource.startsWith('data:image')) {
      try {
        final commaIdx = currentSource.indexOf(',');
        final base64Str =
            commaIdx != -1 ? currentSource.substring(commaIdx + 1) : currentSource;
        return Image.memory(
          base64Decode(base64Str),
          width: 84,
          height: 84,
          fit: BoxFit.cover,
        );
      } catch (_) {}
    }

    return AppNetworkImage(
      imageUrl: currentSource,
      width: 84,
      height: 84,
      fit: BoxFit.cover,
    );
  }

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
            imageUrl != null && imageUrl!.trim().isNotEmpty
                ? Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF7C3AED),
                        width: 2.5,
                      ),
                    ),
                    child: ClipOval(
                      child: _buildAvatar(imageUrl!.trim()),
                    ),
                  )
                : ValueListenableBuilder<String>(
                    valueListenable: ProfileImageService.avatarNotifier,
                    builder: (context, activeAvatar, _) {
                      return GestureDetector(
                        onTap: () => AvatarUploadModal.show(context),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 84,
                              height: 84,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFF7C3AED),
                                  width: 2.5,
                                ),
                              ),
                              child: ClipOval(
                                child: _buildAvatar(activeAvatar),
                              ),
                            ),
                            if (showEditButton)
                              Positioned(
                                right: -2,
                                bottom: -2,
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF7C3AED),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: AppColors.white, width: 2),
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt_rounded,
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),

            const SizedBox(height: AppSpacing.sm),

            Text(
              name,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                fontFamily: "ClashDisplay",
                color: Color(0xFF0F172A),
              ),
            ),

            const SizedBox(height: AppSpacing.xs),

            Text(
              '$email • $phone',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF64748B),
              ),
            ),

            if (gymBranch != null && gymBranch!.trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F3FF),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFDDD6FE), width: 0.8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      size: 13,
                      color: Color(0xFF7C3AED),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      GymBranches.normalize(gymBranch),
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF5B21B6),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.md),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Membership Tier Chip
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
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        badgeIcon,
                        size: 12,
                        color: badgeIconColor ??
                            (badgeTextColor ?? const Color(0xFF9132DB)),
                      ),
                      const SizedBox(width: 6),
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
                const SizedBox(width: 8),

                // KYC Status Chip
                ValueListenableBuilder<bool>(
                  valueListenable: ProfileImageService.kycVerifiedNotifier,
                  builder: (context, isVerified, _) {
                    return InkWell(
                      onTap: () => KycVerificationModal.show(context),
                      borderRadius: BorderRadius.circular(AppRadii.full),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: isVerified
                              ? const Color(0xFFECFDF5)
                              : const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(AppRadii.full),
                          border: Border.all(
                            color: isVerified
                                ? const Color(0xFFA7F3D0)
                                : const Color(0xFFFDE68A),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isVerified
                                  ? Icons.verified_user_rounded
                                  : Icons.shield_outlined,
                              size: 12,
                              color: isVerified
                                  ? const Color(0xFF059669)
                                  : const Color(0xFFD97706),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isVerified ? 'KYC VERIFIED' : 'VERIFY ID',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: isVerified
                                    ? const Color(0xFF059669)
                                    : const Color(0xFFD97706),
                                fontFamily: "ClashDisplay",
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                if (showEditButton) ...[
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => EditProfileModal.show(context, isTrainer: false),
                    borderRadius: BorderRadius.circular(AppRadii.full),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3E8FF),
                        borderRadius: BorderRadius.circular(AppRadii.full),
                        border: Border.all(
                          color: const Color(0xFFDDD6FE),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.edit_rounded,
                            size: 12,
                            color: Color(0xFF7A4DF2),
                          ),
                          SizedBox(width: 4),
                          Text(
                            'EDIT',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF7A4DF2),
                              fontFamily: "ClashDisplay",
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
