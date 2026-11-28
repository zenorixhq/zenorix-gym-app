import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/core/constants/gym_branches.dart';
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

/// Full-Page Coach Profile Screen for Unit 45 Trainers
///
/// Matches the visual structure and typography of the Member ProfileScreen:
/// standard AppBar with back navigation, elevated identity card with uppercase
/// action chips (EDIT, PHOTO & CROP), premium purple accreditation card, and
/// cohesive profile menu tiles.
class CoachProfileScreen extends StatefulWidget {
  final ValueChanged<int>? onSelectTab;

  const CoachProfileScreen({super.key, this.onSelectTab});

  @override
  State<CoachProfileScreen> createState() => _CoachProfileScreenState();
}

class _CoachProfileScreenState extends State<CoachProfileScreen> {
  bool _notificationsEnabled = true;

  void _handleTabNavigation(int tabIndex) {
    if (widget.onSelectTab != null) {
      widget.onSelectTab!(tabIndex);
      context.pop();
    } else {
      context.pop(tabIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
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
          "Profile",
          style: TextStyle(
            fontSize: 24,
            fontFamily: "ClashDisplay",
            fontWeight: FontWeight.w600,
            color: AppColors.black.withValues(alpha: 0.8),
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: ValueListenableBuilder<UserProfile>(
          valueListenable: UserProfileService.profileNotifier,
          builder: (context, userProfile, _) {
            final coachName = userProfile.fullName.isNotEmpty
                ? userProfile.fullName
                : 'Georgia Miller';
            final email = userProfile.email.isNotEmpty
                ? userProfile.email
                : 'coach.georgia@unit45.com';
            final phone = userProfile.phone.isNotEmpty
                ? userProfile.phone
                : '+91 98450 12345';
            final gymBranch = userProfile.gymBranch.isNotEmpty
                ? userProfile.gymBranch
                : 'Unit45 Fitness Academy • Kochi';
            final disciplines = (userProfile.specialization != null &&
                    userProfile.specialization!.trim().isNotEmpty)
                ? userProfile.specialization!
                : 'Strength • Mobility • Group Conditioning';

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  // 1. Identity Card (Matches Client ProfileHeader exactly)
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
                    child: Center(
                      child: Column(
                        children: [
                          ValueListenableBuilder<String>(
                            valueListenable:
                                ProfileImageService.coachAvatarNotifier,
                            builder: (context, activeAvatar, _) {
                              return GestureDetector(
                                onTap: () => AvatarUploadModal.show(context,
                                    isCoach: true),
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
                                        child: ProfileImageService
                                            .buildAvatarWidget(
                                          activeAvatar,
                                          size: 84,
                                          fallback: CircleAvatar(
                                            backgroundColor:
                                                const Color(0xFF7C3AED),
                                            child: Text(
                                              coachName.isNotEmpty
                                                  ? coachName
                                                      .substring(0, 1)
                                                      .toUpperCase()
                                                  : 'C',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 28,
                                              ),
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
                                          color: const Color(0xFF7C3AED),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppColors.white,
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
                              );
                            },
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            coachName,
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
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFAF7EE),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFFD4B151),
                                width: 0.9,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.location_on_rounded,
                                  size: 13,
                                  color: Color(0xFFD4B151),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  GymBranches.normalize(gymBranch),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF251738),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),

                          // Chips Row (Matching Client ProfileHeader uppercase typography)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Role Chip
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: AppSpacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF1C3),
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.full),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.military_tech_rounded,
                                      size: 12,
                                      color: Color(0xFF965D10),
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Personal Trainer',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF965D10),
                                        fontFamily: "ClashDisplay",
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Photo & Crop Chip
                              InkWell(
                                onTap: () => AvatarUploadModal.show(context,
                                    isCoach: true),
                                borderRadius:
                                    BorderRadius.circular(AppRadii.full),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: AppSpacing.xs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF3E8FF),
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.full),
                                    border: Border.all(
                                      color: const Color(0xFFDDD6FE),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.crop_rotate_rounded,
                                        size: 12,
                                        color: Color(0xFF7C3AED),
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'PHOTO & CROP',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF7C3AED),
                                          fontFamily: "ClashDisplay",
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),

                              // EDIT Chip (Uppercase matching client view)
                              InkWell(
                                onTap: () => EditProfileModal.show(context,
                                    isTrainer: true),
                                borderRadius:
                                    BorderRadius.circular(AppRadii.full),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: AppSpacing.xs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEDE9FE),
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.full),
                                    border: Border.all(
                                      color: const Color(0xFFC4B5FD),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.edit_rounded,
                                        size: 12,
                                        color: Color(0xFF6D28D9),
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'EDIT',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF6D28D9),
                                          fontFamily: "ClashDisplay",
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xxl),

                  // 2. Purple Accreditation Card (Matching Client MembershipCard)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF6000F0), Color(0xFF973DFA)],
                      ),
                      borderRadius: BorderRadius.circular(AppRadii.xl),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top Row: Title & Active Badge
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Trainer Accreditation',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'ClashDisplay',
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.white.withValues(alpha: 0.25),
                                borderRadius:
                                    BorderRadius.circular(AppRadii.full),
                                border: Border.all(
                                  color: AppColors.white.withValues(alpha: 0.6),
                                  width: 1,
                                ),
                              ),
                              child: const Text(
                                'COACH ACTIVE',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'ClashDisplay',
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '#TR-4501 • Certified Personal Trainer • Unit 45 Faculty',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: AppColors.white.withValues(alpha: 0.7),
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Active Sessions Pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(AppRadii.full),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.access_time_filled,
                                  size: 12, color: AppColors.white),
                              const SizedBox(width: 5),
                              Text(
                                '${CoachStudioService.sessionsNotifier.value.length} Sessions Today • Active Schedule',
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'ClashDisplay',
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 10),
                        const Divider(height: 1, color: Color(0xFFDDB1FF)),
                        const SizedBox(height: AppSpacing.md),

                        // Bottom Actions Row (Matching client Pass/Pause/Manage pill buttons)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                disciplines,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'ClashDisplay',
                                  color: AppColors.white.withValues(alpha: 0.9),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),

                            // Schedule Pill
                            OutlinedButton.icon(
                              onPressed: () => _handleTabNavigation(1),
                              icon: const Icon(Icons.calendar_today_rounded,
                                  size: 13, color: AppColors.white),
                              label: const Text(
                                'Schedule',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'ClashDisplay',
                                  color: AppColors.white,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                  color: AppColors.white.withValues(alpha: 0.6),
                                  width: 1.2,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.sm,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.full),
                                ),
                              ),
                            ),

                            const SizedBox(width: AppSpacing.xs),

                            // Payouts Pill
                            ElevatedButton(
                              onPressed: () =>
                                  CoachEarningsDialog.show(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.white,
                                foregroundColor: const Color(0xFF6D28D9),
                                elevation: 0,
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: AppSpacing.sm,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.full),
                                ),
                              ),
                              child: const Text(
                                'Earnings',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'ClashDisplay',
                                  color: Color(0xFF6D28D9),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xxl),

                  // 3. Navigation List Tiles
                  Column(
                    spacing: AppSpacing.sm,
                    children: [
                      // Exact matching title: "Edit Profile Information"
                      ProfileMenuTile(
                        icon: Icons.edit_note_rounded,
                        iconColor: const Color(0xFF7C3AED),
                        iconBg: const Color(0xFFEDE9FE),
                        title: 'Edit Profile Information',
                        subtitle:
                            'Name, phone, branch & coaching specializations',
                        onTap: () =>
                            EditProfileModal.show(context, isTrainer: true),
                      ),
                      ProfileMenuTile(
                        icon: Icons.calendar_today_rounded,
                        iconColor: const Color(0xFF7C3AED),
                        iconBg: const Color(0xFFEDE9FE),
                        title: 'My Schedule & Bookings',
                        subtitle: '1-on-1 PT and group classes',
                        onTap: () => _handleTabNavigation(1),
                      ),
                      ProfileMenuTile(
                        icon: Icons.groups_rounded,
                        iconColor: const Color(0xFF7C3AED),
                        iconBg: const Color(0xFFEDE9FE),
                        title: 'Assigned Members',
                        subtitle:
                            'Check-ins, workout programs & notes (${GymBranches.shortName(UserProfileService.currentProfile.gymBranch)})',
                        onTap: () => _handleTabNavigation(2),
                      ),
                      ProfileMenuTile(
                        icon: Icons.fitness_center_rounded,
                        iconColor: const Color(0xFF7C3AED),
                        iconBg: const Color(0xFFEDE9FE),
                        title: 'Workout Plans & Library',
                        subtitle: 'Exercises, sets, reps and progressions',
                        onTap: () => _handleTabNavigation(3),
                      ),
                      ProfileMenuTile(
                        icon: Icons.payments_rounded,
                        iconColor: const Color(0xFFD97706),
                        iconBg: const Color(0xFFFEF3C7),
                        title: 'Earnings & Payouts',
                        subtitle:
                            'Monthly commissions, splits and session rates',
                        onTap: () => CoachEarningsDialog.show(context),
                      ),
                      ProfileMenuTile(
                        icon: Icons.groups_rounded,
                        iconColor: const Color(0xFF7C3AED),
                        iconBg: const Color(0xFFEDE9FE),
                        title: 'Gym Community & Leaderboard',
                        subtitle: 'Social feed, challenges & top rankings',
                        onTap: () => context.push(AppRoutes.community),
                      ),
                      ProfileMenuTile(
                        icon: HugeIcons.strokeRoundedNotification01,
                        iconColor: const Color(0xFFF59E0B),
                        iconBg: const Color(0xFFEEF2FF),
                        title: 'Notifications',
                        subtitle: 'Manage client alerts and booking updates',
                        switchValue: _notificationsEnabled,
                        onSwitchChanged: (v) {
                          setState(() => _notificationsEnabled = v);
                        },
                      ),
                      ProfileMenuTile(
                        icon: Icons.person_rounded,
                        iconColor: const Color(0xFF7C3AED),
                        iconBg: const Color(0xFFEDE9FE),
                        title: 'Switch to Member View',
                        subtitle:
                            'Access workouts and schedule as Anagh Sanil',
                        onTap: () async {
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
                        subtitle: 'Sign out of your Unit 45 coach account',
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
            );
          },
        ),
      ),
    );
  }
}
