import 'dart:convert';
import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/core/constants/gym_branches.dart';
import 'package:fitnessapp/features/admin/presentation/widgets/admin_ui_components.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/avatar_upload_modal.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/profile_menu_tile.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:fitnessapp/shared/widgets/app_network_image.dart';
import 'package:fitnessapp/shared/widgets/confirmation_dialog.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

/// Admin Profile Screen aligned visually with Client ProfileScreen & CoachProfileScreen.
class AdminProfileScreen extends StatefulWidget {
  const AdminProfileScreen({super.key});

  @override
  State<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends State<AdminProfileScreen> {
  bool _notificationsEnabled = true;

  Widget _buildAdminAvatar(String source) {
    if (source.startsWith('data:image')) {
      try {
        final commaIdx = source.indexOf(',');
        final base64Str =
            commaIdx != -1 ? source.substring(commaIdx + 1) : source;
        return Image.memory(
          base64Decode(base64Str),
          width: 84,
          height: 84,
          fit: BoxFit.cover,
        );
      } catch (_) {}
    }

    if (source.isNotEmpty && source != ProfileImageService.defaultAvatar) {
      return AppNetworkImage(
        imageUrl: source,
        width: 84,
        height: 84,
        fit: BoxFit.cover,
        errorWidget: _defaultUnit45Emblem(),
      );
    }

    return _defaultUnit45Emblem();
  }

  Widget _defaultUnit45Emblem() {
    return Container(
      width: 84,
      height: 84,
      decoration: const BoxDecoration(
        color: Color(0xFF090A0B),
        shape: BoxShape.circle,
      ),
      padding: const EdgeInsets.all(16),
      child: Image.asset(
        'assets/images/unit45_emblem_white.png',
        fit: BoxFit.contain,
      ),
    );
  }

  void _showBranchDetails() {
    showAdminModal(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Branch details',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              fontFamily: 'ClashDisplay',
              color: AdminTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...GymBranches.all.map((b) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        color: Color(0xFF16A34A),
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            b,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'ClashDisplay',
                              color: AdminTheme.textPrimary,
                            ),
                          ),
                          const Text(
                            'Active · Kochi, Kerala',
                            style: TextStyle(
                              fontSize: 12,
                              color: AdminTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
          ),
        ],
      ),
    );
  }

  void _showSecurityModal() {
    showAdminModal(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Password & security',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              fontFamily: 'ClashDisplay',
              color: AdminTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Club Owner Console is protected by role-based access control. Email: admin@unit45gym.com',
            style: TextStyle(fontSize: 13, color: AdminTheme.textSecondary),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(
            Icons.arrow_back_ios,
            color: AppColors.black,
            size: 24,
          ),
        ),
        title: Text(
          'Profile',
          style: TextStyle(
            fontSize: 24,
            fontFamily: 'ClashDisplay',
            fontWeight: FontWeight.w600,
            color: AppColors.black.withValues(alpha: 0.8),
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            spacing: AppSpacing.xxl,
            children: [
              // 1. Identity Card (matches Client ProfileHeader & CoachProfileScreen)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.xxl,
                  horizontal: AppSpacing.lg,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                ),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () => AvatarUploadModal.show(
                        context,
                        title: 'Update Club Owner Photo',
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          ValueListenableBuilder<String>(
                            valueListenable: ProfileImageService.avatarNotifier,
                            builder: (_, activeAvatar, _) {
                              return Container(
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
                                  child: _buildAdminAvatar(activeAvatar),
                                ),
                              );
                            },
                          ),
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
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Text(
                      'Unit45 Fitness',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'ClashDisplay',
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'admin@unit45gym.com',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(AppRadii.full),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.vpn_key_rounded,
                            size: 13,
                            color: Color(0xFFB45309),
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Club Owner',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF92400E),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Menu Tiles (matches Client & Trainer ProfileMenuTile layout)
              Column(
                spacing: AppSpacing.sm,
                children: [
                  ProfileMenuTile(
                    icon: Icons.location_on_rounded,
                    iconColor: const Color(0xFF16A34A),
                    iconBg: const Color(0xFFDCFCE7),
                    title: 'Branch details',
                    subtitle: 'Vyttila & M.G. Road · Kochi',
                    onTap: _showBranchDetails,
                  ),
                  ProfileMenuTile(
                    icon: Icons.people_alt_rounded,
                    iconColor: const Color(0xFF2563EB),
                    iconBg: const Color(0xFFDBEAFE),
                    title: 'Trainers & clients',
                    subtitle: 'Manage branch assignments',
                    onTap: () => context.push(AppRoutes.adminTrainersClients),
                  ),
                  ProfileMenuTile(
                    icon: Icons.groups_rounded,
                    iconColor: const Color(0xFF7C3AED),
                    iconBg: const Color(0xFFEDE9FE),
                    title: 'Gym Community & Leaderboard',
                    subtitle: 'Social feed, challenges & rankings',
                    onTap: () => context.push(AppRoutes.community),
                  ),
                  ProfileMenuTile(
                    icon: Icons.shield_outlined,
                    iconColor: const Color(0xFF7C3AED),
                    iconBg: const Color(0xFFEDE9FE),
                    title: 'Password & security',
                    subtitle: 'Role-based console protection',
                    onTap: _showSecurityModal,
                  ),
                  ProfileMenuTile(
                    icon: HugeIcons.strokeRoundedNotification01,
                    iconColor: const Color(0xFFF59E0B),
                    iconBg: const Color(0xFFEEF2FF),
                    title: 'Notifications',
                    subtitle: 'Manage club alerts and renewal updates',
                    switchValue: _notificationsEnabled,
                    onSwitchChanged: (v) {
                      setState(() => _notificationsEnabled = v);
                    },
                    onTap: () {
                      setState(() => _notificationsEnabled = !_notificationsEnabled);
                    },
                  ),
                  ProfileMenuTile(
                    icon: Icons.sports_rounded,
                    iconColor: const Color(0xFF7C3AED),
                    iconBg: const Color(0xFFEDE9FE),
                    title: 'Switch to Coach Studio',
                    subtitle: 'View coaching workspace as Coach Georgia',
                    onTap: () async {
                      final router = GoRouter.of(context);
                      await AuthService.signIn(
                        email: 'georgia@unit45gym.com',
                        password: 'Password123',
                      );
                      await ProfileImageService.syncForCurrentUser();
                      router.go(AppRoutes.coachStudio);
                    },
                  ),
                  ProfileMenuTile(
                    icon: Icons.person_rounded,
                    iconColor: const Color(0xFF7C3AED),
                    iconBg: const Color(0xFFEDE9FE),
                    title: 'Switch to Member View',
                    subtitle: 'Access workouts and schedule as Anagh Sanil',
                    onTap: () async {
                      final router = GoRouter.of(context);
                      await AuthService.signIn(
                        email: 'member@unit45.com',
                        password: 'Password123',
                      );
                      await ProfileImageService.syncForCurrentUser();
                      router.go(AppRoutes.home);
                    },
                  ),
                  ProfileMenuTile(
                    icon: HugeIcons.strokeRoundedLogoutSquare01,
                    iconColor: const Color(0xFFC10000),
                    iconBg: const Color(0xFFFFEFEF),
                    title: 'Logout',
                    subtitle: 'Sign out of your Unit 45 admin account',
                    showChevron: false,
                    onTap: () {
                      final router = GoRouter.of(context);
                      ConfirmationDialog.show(
                        context: context,
                        imagePath: 'assets/images/toast/logout.png',
                        title: 'Logout?',
                        description:
                            'Are you sure you want to log out of your account?',
                        primaryButtonText: 'Stay Logged In',
                        secondaryButtonText: 'Logout',
                        onPrimary: () {},
                        onSecondary: () async {
                          await AuthService.signOut();
                          router.go(AppRoutes.login);
                        },
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
