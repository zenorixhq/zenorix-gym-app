import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/membership_card.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/profile_header.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/profile_menu_section.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/profile_menu_tile.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            spacing: AppSpacing.xxl,
            children: [
              ProfileHeader(
                imageUrl: 'https://i.pravatar.cc/300',
                name: 'Bhaavan',
                email: 'alex.morgan@unit45.com',
                phone: '+91 8888888888',
              ),
              MembershipCard(),
              ProfileMenuSection(
                title: 'MY FITNESS',
                items: [
                  ProfileMenuTile(
                    icon: HugeIcons.strokeRoundedActivity03,
                    title: 'Body Analysis',
                    subtitle: 'View your body composition',
                    onTap: () {},
                  ),
                ],
              ),
              ProfileMenuSection(
                title: 'APP',
                items: [
                  ProfileMenuTile(
                    icon: HugeIcons.strokeRoundedActivity03,
                    title: 'Connected Devices',
                    subtitle: 'Apple Watch, heart rate monitors',
                    onTap: () {},
                  ),
                  ProfileMenuTile(
                    icon: HugeIcons.strokeRoundedActivity03,
                    title: 'Notifications',
                    subtitle: 'Manage your notification preferences',
                    onTap: () {},
                  ),
                  ProfileMenuTile(
                    icon: HugeIcons.strokeRoundedActivity03,
                    title: 'Preferences',
                    subtitle: 'Units, theme & language',
                    onTap: () {},
                  ),
                ],
              ),
              ProfileMenuSection(
                title: 'SUPPORT',
                items: [
                  ProfileMenuTile(
                    icon: HugeIcons.strokeRoundedActivity03,
                    title: 'Help & Support',
                    subtitle: 'FAQs and gym support team',
                    onTap: () {},
                  ),
                  ProfileMenuTile(
                    icon: HugeIcons.strokeRoundedActivity03,
                    title: 'Privacy & Security',
                    subtitle: 'Data permissions & terms',
                    onTap: () {},
                  ),
                ],
              ),
              ProfileMenuSection(
                title: 'ACCOUNT',
                items: [
                  ProfileMenuTile(
                    icon: HugeIcons.strokeRoundedActivity03,
                    title: 'Logout',
                    onTap: () {},
                  ),
                  ProfileMenuTile(
                    icon: HugeIcons.strokeRoundedActivity03,
                    title: 'Deactivate Membership',
                    onTap: () {},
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
