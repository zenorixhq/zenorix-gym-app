import 'dart:convert';
import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/core/constants/gym_branches.dart';
import 'package:fitnessapp/features/admin/presentation/widgets/admin_ui_components.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/avatar_upload_modal.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:fitnessapp/shared/widgets/app_network_image.dart';
import 'package:fitnessapp/shared/widgets/confirmation_dialog.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
          width: 74,
          height: 74,
          fit: BoxFit.cover,
        );
      } catch (_) {}
    }

    if (source.isNotEmpty && source != ProfileImageService.defaultAvatar) {
      return AppNetworkImage(
        imageUrl: source,
        width: 74,
        height: 74,
        fit: BoxFit.cover,
        errorWidget: _defaultUnit45Emblem(),
      );
    }

    return _defaultUnit45Emblem();
  }

  Widget _defaultUnit45Emblem() {
    return Container(
      width: 74,
      height: 74,
      decoration: const BoxDecoration(
        color: Color(0xFF090A0B),
        shape: BoxShape.circle,
      ),
      padding: const EdgeInsets.all(14),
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

  void _showNotificationsModal() {
    showAdminModal(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Notifications',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: 'ClashDisplay',
                color: AdminTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: AdminTheme.primaryPurple,
              title: const Text(
                'Club & Renewal Alerts',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'ClashDisplay',
                ),
              ),
              subtitle: const Text(
                'Membership expiries, payments & check-in alerts',
                style: TextStyle(fontSize: 12, color: AdminTheme.textSecondary),
              ),
              value: _notificationsEnabled,
              onChanged: (v) {
                setModalState(() => _notificationsEnabled = v);
                setState(() => _notificationsEnabled = v);
              },
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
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
      backgroundColor: AdminTheme.bg,
      appBar: AppBar(
        backgroundColor: AdminTheme.bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AdminTheme.textPrimary,
            size: 20,
          ),
        ),
        title: const Text(
          'Profile',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'ClashDisplay',
            color: AdminTheme.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(19, 8, 19, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Identity Card (matches uploaded UI)
                  AdminCard(
                    padding: const EdgeInsets.symmetric(
                      vertical: 22,
                      horizontal: 18,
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
                                valueListenable:
                                    ProfileImageService.avatarNotifier,
                                builder: (_, activeAvatar, _) {
                                  return Container(
                                    width: 76,
                                    height: 76,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFF7C3AED),
                                        width: 2,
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
                                  width: 26,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF683AD1),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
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
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Unit45 Fitness',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'ClashDisplay',
                            color: AdminTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(20),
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

                  const SizedBox(height: 14),

                  // 2. Menu Card (matches uploaded UI)
                  AdminCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    child: Column(
                      children: [
                        _menuTile(
                          icon: Icons.location_on_rounded,
                          iconColor: const Color(0xFF16A34A),
                          iconBg: const Color(0xFFDCFCE7),
                          title: 'Branch details',
                          subtitle: 'Kochi',
                          onTap: _showBranchDetails,
                        ),
                        const Divider(color: AdminTheme.border, height: 1),
                        _menuTile(
                          icon: Icons.people_alt_rounded,
                          iconColor: const Color(0xFF2563EB),
                          iconBg: const Color(0xFFDBEAFE),
                          title: 'Trainers & clients',
                          subtitle: 'Manage branch assignments',
                          onTap: () =>
                              context.push(AppRoutes.adminTrainersClients),
                        ),
                        const Divider(color: AdminTheme.border, height: 1),
                        _menuTile(
                          icon: Icons.notifications_none_rounded,
                          iconColor: const Color(0xFFD97706),
                          iconBg: const Color(0xFFFEF3C7),
                          title: 'Notifications',
                          onTap: _showNotificationsModal,
                        ),
                        const Divider(color: AdminTheme.border, height: 1),
                        _menuTile(
                          icon: Icons.shield_outlined,
                          iconColor: const Color(0xFF683AD1),
                          iconBg: const Color(0xFFEDE9FE),
                          title: 'Password & security',
                          onTap: _showSecurityModal,
                        ),
                        const Divider(color: AdminTheme.border, height: 1),
                        _menuTile(
                          icon: Icons.groups_rounded,
                          iconColor: const Color(0xFF7C3AED),
                          iconBg: const Color(0xFFEDE9FE),
                          title: 'Gym Community & Leaderboard',
                          subtitle: 'Social feed, challenges & rankings',
                          onTap: () => context.push(AppRoutes.community),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // 3. Switch view pills
                  const Padding(
                    padding: EdgeInsets.only(left: 4, bottom: 8),
                    child: Text(
                      'Switch view',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AdminTheme.textSecondary,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final router = GoRouter.of(context);
                            await AuthService.signIn(
                              email: 'georgia@unit45gym.com',
                              password: 'Password123',
                            );
                            await ProfileImageService.syncForCurrentUser();
                            router.go(AppRoutes.coachStudio);
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEDE9FE),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              'Trainer view',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'ClashDisplay',
                                color: Color(0xFF683AD1),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final router = GoRouter.of(context);
                            await AuthService.signIn(
                              email: 'member@unit45.com',
                              password: 'Password123',
                            );
                            await ProfileImageService.syncForCurrentUser();
                            router.go(AppRoutes.home);
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEDE9FE),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              'Member view',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'ClashDisplay',
                                color: Color(0xFF683AD1),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // 4. Sign out button (opens 1-click ConfirmationDialog)
                  Center(
                    child: TextButton(
                      onPressed: () {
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
                      child: const Text(
                        'Sign out',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFDC2626),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _menuTile({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'ClashDisplay',
                      color: AdminTheme.textPrimary,
                    ),
                  ),
                  if (subtitle != null && subtitle.isNotEmpty) ...[
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AdminTheme.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AdminTheme.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
