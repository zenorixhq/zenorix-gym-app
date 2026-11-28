import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/avatar_upload_modal.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/edit_profile_modal.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/profile_menu_tile.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:fitnessapp/features/profile/services/user_profile_service.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_earnings_dialog.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/shared/widgets/confirmation_dialog.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class CoachProfileModal extends StatelessWidget {
  final ValueChanged<int> onSelectTab;

  const CoachProfileModal({super.key, required this.onSelectTab});

  static Future<void> show(BuildContext context, {required ValueChanged<int> onSelectTab}) async {
    final selectedTab = await context.push<int>(AppRoutes.coachProfile);
    if (selectedTab != null) {
      onSelectTab(selectedTab);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<UserProfile>(
      valueListenable: UserProfileService.profileNotifier,
      builder: (context, userProfile, _) {
        final coachName = userProfile.fullName.isNotEmpty
            ? userProfile.fullName
            : 'Coach Georgia Miller';
        final gymBranch = userProfile.gymBranch.isNotEmpty
            ? userProfile.gymBranch
            : 'Unit45 Fitness Academy · Kochi';
        final disciplines = (userProfile.specialization != null &&
                userProfile.specialization!.trim().isNotEmpty)
            ? userProfile.specialization!
            : 'Strength · Mobility · Group Conditioning';

        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.88,
          ),
          padding: const EdgeInsets.only(
            top: AppSpacing.md,
            left: AppSpacing.xl,
            right: AppSpacing.xl,
          ),
          decoration: const BoxDecoration(
            color: Color(0xFFF7F7F7),
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xxl)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(AppRadii.full),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Coach Profile',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'ClashDisplay',
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Scrollable Content
                Flexible(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                    child: Column(
                      children: [
                        // Identity Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: ValueListenableBuilder<String>(
                            valueListenable: ProfileImageService.coachAvatarNotifier,
                            builder: (context, activeAvatar, _) {
                              return Column(
                                children: [
                                  GestureDetector(
                                    onTap: () => AvatarUploadModal.show(context, isCoach: true),
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Container(
                                          width: 80,
                                          height: 80,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(color: const Color(0xFF8440DF), width: 2.5),
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(0xFF8440DF).withValues(alpha: 0.2),
                                                blurRadius: 12,
                                                offset: const Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          child: ClipOval(
                                            child: ProfileImageService.buildAvatarWidget(
                                              activeAvatar,
                                              size: 80,
                                              fallback: CircleAvatar(
                                                backgroundColor: const Color(0xFF7C3AED),
                                                child: Text(
                                                  coachName.isNotEmpty
                                                      ? coachName.substring(0, 1).toUpperCase()
                                                      : 'C',
                                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          right: -2,
                                          bottom: -2,
                                          child: Container(
                                            width: 28,
                                            height: 28,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF8440DF),
                                              shape: BoxShape.circle,
                                              border: Border.all(color: Colors.white, width: 2),
                                              boxShadow: const [
                                                BoxShadow(
                                                  color: Color(0x33000000),
                                                  blurRadius: 4,
                                                  offset: Offset(0, 2),
                                                ),
                                              ],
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
                                  Text(
                                    coachName,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: 'ClashDisplay',
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    gymBranch,
                                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFF1C3),
                                          borderRadius: BorderRadius.circular(AppRadii.full),
                                        ),
                                        child: const Text(
                                          'Personal Trainer',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF965D10),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      InkWell(
                                        onTap: () => AvatarUploadModal.show(context, isCoach: true),
                                        borderRadius: BorderRadius.circular(AppRadii.full),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF3E8FF),
                                            borderRadius: BorderRadius.circular(AppRadii.full),
                                            border: Border.all(color: const Color(0xFFDDD6FE), width: 1),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.crop_rotate_rounded, size: 13, color: Color(0xFF7C3AED)),
                                              SizedBox(width: 4),
                                              Text(
                                                'PHOTO & CROP',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: Color(0xFF7C3AED),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      InkWell(
                                        onTap: () => EditProfileModal.show(context, isTrainer: true),
                                        borderRadius: BorderRadius.circular(AppRadii.full),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFEDE9FE),
                                            borderRadius: BorderRadius.circular(AppRadii.full),
                                            border: Border.all(color: const Color(0xFFC4B5FD), width: 1),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.edit_rounded, size: 13, color: Color(0xFF6D28D9)),
                                              SizedBox(width: 4),
                                              Text(
                                                'EDIT',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: Color(0xFF6D28D9),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Purple Summary Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF330654), Color(0xFF9235E8)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Trainer Profile',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  fontFamily: 'ClashDisplay',
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                disciplines,
                                style: const TextStyle(fontSize: 12, color: Color(0xFFEEE1FC)),
                              ),
                              const Divider(color: Colors.white24, height: 24),
                              Text(
                                '${CoachStudioService.membersNotifier.value.length} assigned members · ${CoachStudioService.sessionsNotifier.value.length} sessions today',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Navigation list tiles matching client ProfileMenuTile exactly
                        Column(
                          spacing: AppSpacing.sm,
                          children: [
                            ProfileMenuTile(
                              icon: Icons.edit_note_rounded,
                              iconColor: const Color(0xFF7C3AED),
                              iconBg: const Color(0xFFEDE9FE),
                              title: 'Edit Profile Information',
                              subtitle: 'Name, phone, branch & coaching specializations',
                              onTap: () => EditProfileModal.show(context, isTrainer: true),
                            ),
                            ProfileMenuTile(
                              icon: Icons.calendar_today_rounded,
                          iconColor: const Color(0xFF7C3AED),
                          iconBg: const Color(0xFFEDE9FE),
                          title: 'My Schedule',
                          subtitle: '1-on-1 PT and group classes',
                          onTap: () {
                            Navigator.pop(context);
                            onSelectTab(1);
                          },
                        ),
                        ProfileMenuTile(
                          icon: Icons.groups_rounded,
                          iconColor: const Color(0xFF7C3AED),
                          iconBg: const Color(0xFFEDE9FE),
                          title: 'Assigned Members',
                          subtitle: 'Check-ins, progress and notes',
                          onTap: () {
                            Navigator.pop(context);
                            onSelectTab(2);
                          },
                        ),
                        ProfileMenuTile(
                          icon: Icons.fitness_center_rounded,
                          iconColor: const Color(0xFF7C3AED),
                          iconBg: const Color(0xFFEDE9FE),
                          title: 'Workout Plans',
                          subtitle: 'Exercises, sets and reps',
                          onTap: () {
                            Navigator.pop(context);
                            onSelectTab(3);
                          },
                        ),
                        ProfileMenuTile(
                          icon: Icons.payments_rounded,
                          iconColor: const Color(0xFFD97706),
                          iconBg: const Color(0xFFFEF3C7),
                          title: 'Earnings & Commissions',
                          subtitle: 'Monthly payouts, splits and session rates',
                          onTap: () {
                            Navigator.pop(context);
                            CoachEarningsDialog.show(context);
                          },
                        ),
                        ProfileMenuTile(
                          icon: HugeIcons.strokeRoundedNotification01,
                          iconColor: const Color(0xFFF59E0B),
                          iconBg: const Color(0xFFEEF2FF),
                          title: 'Notifications',
                          subtitle: 'Manage client and class alerts',
                          switchValue: true,
                          onSwitchChanged: (_) {},
                        ),
                        ProfileMenuTile(
                          icon: Icons.person_rounded,
                          iconColor: const Color(0xFF7C3AED),
                          iconBg: const Color(0xFFEDE9FE),
                          title: 'Switch to Client View',
                          subtitle: 'Access workouts and schedule as Anagh Sanil',
                          onTap: () async {
                            Navigator.pop(context);
                            await AuthService.signIn(
                              email: 'member@unit45.com',
                              password: 'Password123',
                            );
                            await ProfileImageService.syncForCurrentUser();
                            if (context.mounted) {
                              context.go(AppRoutes.home);
                            }
                          },
                        ),
                        ProfileMenuTile(
                          icon: HugeIcons.strokeRoundedLogoutSquare01,
                          iconColor: const Color(0xFFC10000),
                          iconBg: const Color(0xFFFFEFEF),
                          title: 'Logout',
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
                                if (context.mounted && Navigator.canPop(context)) {
                                  Navigator.pop(context);
                                }
                                router.go(AppRoutes.login);
                              },
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
      },
    );
  }
}
