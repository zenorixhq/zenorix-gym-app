import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/admin/services/admin_service.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/membership/presentation/widgets/freeze_membership_modal.dart';
import 'package:fitnessapp/features/membership/presentation/widgets/membership_checkout_modal.dart';
import 'package:fitnessapp/features/membership/services/membership_service.dart';
import 'package:fitnessapp/features/trainer/models/booking_model.dart';
import 'package:fitnessapp/features/trainer/services/booking_service.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/connected_devices_modal.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/edit_profile_modal.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/invite_friend_modal.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/kyc_verification_modal.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/membership_card.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/profile_header.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/profile_menu_tile.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:fitnessapp/features/profile/services/user_profile_service.dart';
import 'package:fitnessapp/features/profile/services/wearables_service.dart';
import 'package:fitnessapp/shared/widgets/confirmation_dialog.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    BookingService.fetchMyBookings();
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
        child: ValueListenableBuilder<String>(
          valueListenable: MembershipService.currentTierNotifier,
          builder: (context, activeTier, _) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                spacing: AppSpacing.xxl,
                children: [
                  ValueListenableBuilder<UserProfile>(
                    valueListenable: UserProfileService.profileNotifier,
                    builder: (context, userProfile, _) {
                      return ProfileHeader(
                        name: userProfile.fullName,
                        email: userProfile.email,
                        phone: userProfile.phone,
                        gymBranch: userProfile.gymBranch,
                        badgeText: MembershipService.tierBadgeText(activeTier),
                        badgeIcon: MembershipService.tierBadgeIcon(activeTier),
                        badgeBgColor: MembershipService.tierBadgeBgColor(activeTier),
                        badgeTextColor: MembershipService.tierBadgeTextColor(activeTier),
                      );
                    },
                  ),
                  MembershipCard(
                    tier: activeTier,
                    onUpgrade: () {
                      MembershipCheckoutModal.show(
                        context,
                        targetTier: activeTier == 'basic' ? 'pro' : activeTier,
                        initialPeriod: MembershipService.currentBillingPeriod,
                      );
                    },
                  ),
              Column(
                spacing: AppSpacing.sm,
                children: [
                  ProfileMenuTile(
                    icon: Icons.edit_note_rounded,
                    iconColor: const Color(0xFF7C3AED),
                    iconBg: const Color(0xFFEDE9FE),
                    title: 'Edit Profile Information',
                    subtitle: 'Name, phone, address & gym preferences',
                    onTap: () => EditProfileModal.show(context, isTrainer: false),
                  ),
                  ValueListenableBuilder<String>(
                    valueListenable: CoachStudioService.assignedCoachNotifier,
                    builder: (context, liveCoach, _) {
                      return ValueListenableBuilder<List<BookingModel>>(
                        valueListenable: BookingService.myBookingsNotifier,
                        builder: (context, bookings, _) {
                          final activeCount =
                              BookingService.filterUpcoming(bookings).length;
                          final profileName =
                              UserProfileService.currentProfile.fullName.trim().toLowerCase();
                          final matchingMembers = AdminService.membersNotifier.value.where(
                            (m) => m.name.trim().toLowerCase() == profileName,
                          );
                          final adminCoach = matchingMembers.isNotEmpty
                              ? matchingMembers.first.assignedTrainer.trim()
                              : '';
                          final assignedCoach = liveCoach.trim().isNotEmpty
                              ? liveCoach.trim()
                              : adminCoach;
                          final coachPrefix = assignedCoach.isNotEmpty
                              ? 'Coach: $assignedCoach • '
                              : 'No coach assigned yet • ';
                          final subtitle = activeCount > 0
                              ? '$coachPrefix$activeCount Active Booking${activeCount > 1 ? 's' : ''}'
                              : '${coachPrefix}Book 1-on-1 PT or Gym Classes';

                          return ProfileMenuTile(
                            imageUrl:
                                'https://images.unsplash.com/photo-1594381898411-846e7d193883?auto=format&fit=crop&w=400&q=80',
                            title: 'Trainers & Class Schedule',
                            subtitle: subtitle,
                            onTap: () => context.push(
                              AppRoutes.trainerDetails,
                              extra: activeCount > 0 ? 2 : 0,
                            ),
                          );
                        },
                      );
                    },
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
                    icon: HugeIcons.strokeRoundedActivity03,
                    iconColor: const Color(0xFF1D4ED8),
                    iconBg: const Color(0xFFEEF2FF),
                    title: 'Body Analysis',
                    subtitle: 'View your body composition',
                    onTap: () => context.push(AppRoutes.home, extra: 1),
                  ),
                  ProfileMenuTile(
                    icon: Icons.emoji_events_rounded,
                    iconColor: const Color(0xFFD97706),
                    iconBg: const Color(0xFFFEF3C7),
                    title: 'Achievements & Badges',
                    subtitle: 'Milestones, PRs & Streaks',
                    onTap: () => context.push(AppRoutes.badges),
                  ),
                  ProfileMenuTile(
                    icon: Icons.card_giftcard_rounded,
                    iconColor: const Color(0xFFEC4899),
                    iconBg: const Color(0xFFFDF2F8),
                    title: 'Invite a Friend',
                    subtitle: 'Free 1-Day Pass • Code: U45-GUEST-FREE',
                    onTap: () => InviteFriendModal.show(context),
                  ),
                  ListenableBuilder(
                    listenable: Listenable.merge([
                      WearablesService.isGoogleFitConnectedNotifier,
                      WearablesService.isWearOSConnectedNotifier,
                      WearablesService.isSamsungHealthConnectedNotifier,
                    ]),
                    builder: (context, _) {
                      final hasDevice = WearablesService.hasAnyConnectedDevice;
                      final primaryName = WearablesService.primaryConnectedDeviceName;
                      return ProfileMenuTile(
                        icon: HugeIcons.strokeRoundedSmartWatch03,
                        iconColor: const Color(0xFF9132DB),
                        iconBg: const Color(0xFFF5E8FF),
                        title: 'Connected Devices',
                        subtitle: hasDevice
                            ? '$primaryName • Active & Synced'
                            : 'Not Connected • Tap to link Google Fit',
                        onTap: () => ConnectedDevicesModal.show(context),
                      );
                    },
                  ),
                  ProfileMenuTile(
                    icon: Icons.photo_camera_front_rounded,
                    iconColor: const Color(0xFF2563EB),
                    iconBg: const Color(0xFFEFF6FF),
                    title: 'Progress Photos Vault',
                    subtitle: 'Private Before & After comparison slider',
                    onTap: () => context.push(AppRoutes.progressPhotos),
                  ),
                  ValueListenableBuilder<bool>(
                    valueListenable: ProfileImageService.kycVerifiedNotifier,
                    builder: (context, isKycVerified, _) {
                      return ProfileMenuTile(
                        icon: isKycVerified
                            ? Icons.verified_user_rounded
                            : Icons.shield_outlined,
                        iconColor: isKycVerified
                            ? const Color(0xFF059669)
                            : const Color(0xFFD97706),
                        iconBg: isKycVerified
                            ? const Color(0xFFECFDF5)
                            : const Color(0xFFFEF3C7),
                        title: isKycVerified
                            ? 'ID Verified (KYC)'
                            : 'Verify Identity (KYC)',
                        subtitle: isKycVerified
                            ? 'Passport / ID Verified • Gate pass approved'
                            : 'Upload ID document & photo for turnstile access',
                        onTap: () => KycVerificationModal.show(context),
                      );
                    },
                  ),
                  ValueListenableBuilder<bool>(
                    valueListenable: MembershipService.isFrozenNotifier,
                    builder: (context, isFrozen, _) {
                      return ProfileMenuTile(
                        icon: isFrozen
                            ? Icons.pause_circle_filled
                            : Icons.pause_circle_outline,
                        iconColor: isFrozen
                            ? const Color(0xFFD97706)
                            : const Color(0xFF7C3AED),
                        iconBg: isFrozen
                            ? const Color(0xFFFEF3C7)
                            : const Color(0xFFF3E8FF),
                        title: isFrozen
                            ? 'Membership Paused'
                            : 'Pause / Freeze Pass',
                        subtitle: isFrozen
                            ? 'Paused for ${MembershipService.freezeReason ?? "Break"} • Tap to resume'
                            : 'Temporarily put your membership on hold',
                        onTap: () {
                          if (isFrozen) {
                            ConfirmationDialog.show(
                              context: context,
                              imagePath: 'assets/images/toast/logout.png',
                              title: 'Resume Membership?',
                              description:
                                  'Your gym pass and turnstile gate access will be reactivated immediately.',
                              primaryButtonText: 'Keep Paused',
                              secondaryButtonText: 'Resume Now',
                              onPrimary: () {},
                              onSecondary: () async {
                                await MembershipService.unfreezeMembership();
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Row(
                                        children: [
                                          Icon(Icons.check_circle,
                                              color: Color(0xFF10B981),
                                              size: 18),
                                          SizedBox(width: 8),
                                          Text('Membership resumed!'),
                                        ],
                                      ),
                                      backgroundColor: Color(0xFF0F172A),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              },
                            );
                          } else {
                            FreezeMembershipModal.show(context);
                          }
                        },
                      );
                    },
                  ),
                  ProfileMenuTile(
                    icon: HugeIcons.strokeRoundedNotification01,
                    iconColor: Color(0xFFF59E0B),
                    iconBg: Color(0xFFEEF2FF),
                    title: 'Notifications',
                    subtitle: 'Manage your notification preferences',
                    switchValue: notificationsEnabled,
                    onSwitchChanged: (value) {
                      setState(() {
                        notificationsEnabled = value;
                      });
                    },
                    onTap: () {
                      setState(() {
                        notificationsEnabled = !notificationsEnabled;
                      });
                    },
                  ),
                  ProfileMenuTile(
                    icon: Icons.sports_rounded,
                    iconColor: const Color(0xFF7C3AED),
                    iconBg: const Color(0xFFEDE9FE),
                    title: 'Switch to Coach Studio',
                    subtitle: 'Manage client plans as Coach Georgia',
                    onTap: () async {
                      await AuthService.signIn(
                        email: 'georgia@unit45gym.com',
                        password: 'Password123',
                      );
                      await ProfileImageService.syncForCurrentUser();
                      if (context.mounted) {
                        context.go(AppRoutes.coachStudio);
                      }
                    },
                  ),
                  ProfileMenuTile(
                    icon: HugeIcons.strokeRoundedLogoutSquare01,
                    iconColor: Color(0xFFC10000),
                    iconBg: Color(0xFFFFEFEF),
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
