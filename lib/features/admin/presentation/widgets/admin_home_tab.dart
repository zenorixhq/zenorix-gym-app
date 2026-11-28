import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/features/admin/models/admin_models.dart';
import 'package:fitnessapp/features/admin/presentation/widgets/admin_ui_components.dart';
import 'package:fitnessapp/features/admin/services/admin_service.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AdminHomeTab extends StatelessWidget {
  final void Function(int tabIndex, {String? memberFilter, String? manageSection})
      onNavigate;

  const AdminHomeTab({super.key, required this.onNavigate});

  void _showAccountMenu(BuildContext context) {
    showAdminModal(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: AdminTheme.lavenderBg,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Text(
                  '45',
                  style: TextStyle(
                    fontFamily: 'ClashDisplay',
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: AdminTheme.lavenderInk,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Unit 45 Admin',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'ClashDisplay',
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'Club Owner • Unit45 Fitness Academy',
                      style: TextStyle(
                        fontSize: 12,
                        color: AdminTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(ctx),
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: AdminTheme.border, height: 1),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFEDE9FE),
              child: Icon(Icons.groups_rounded, color: Color(0xFF7C3AED), size: 20),
            ),
            title: const Text(
              'Gym Community & Leaderboard',
              style: TextStyle(
                fontFamily: 'ClashDisplay',
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            subtitle: const Text(
              'Social feed, challenges & top rankings',
              style: TextStyle(fontSize: 12, color: AdminTheme.textSecondary),
            ),
            onTap: () {
              Navigator.pop(ctx);
              context.push(AppRoutes.community);
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFFEF3C7),
              child: Icon(Icons.sports_gymnastics_rounded, color: Color(0xFFD97706), size: 18),
            ),
            title: const Text(
              'Switch to Trainer View',
              style: TextStyle(
                fontFamily: 'ClashDisplay',
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            subtitle: const Text(
              'Coach Georgia Miller studio',
              style: TextStyle(fontSize: 12, color: AdminTheme.textSecondary),
            ),
            onTap: () async {
              Navigator.pop(ctx);
              await AuthService.signIn(
                email: 'georgia@unit45gym.com',
                password: 'Password123',
              );
              await ProfileImageService.syncForCurrentUser();
              if (context.mounted) context.go(AppRoutes.coachStudio);
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFE0F2FE),
              child: Icon(Icons.person_rounded, color: Color(0xFF0284C7), size: 18),
            ),
            title: const Text(
              'Switch to Member View',
              style: TextStyle(
                fontFamily: 'ClashDisplay',
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            subtitle: const Text(
              'Anagh Sanil member dashboard',
              style: TextStyle(fontSize: 12, color: AdminTheme.textSecondary),
            ),
            onTap: () async {
              Navigator.pop(ctx);
              await AuthService.signIn(
                email: 'member@unit45.com',
                password: 'Password123',
              );
              await ProfileImageService.syncForCurrentUser();
              if (context.mounted) context.go(AppRoutes.home);
            },
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                final router = GoRouter.of(context);
                Navigator.pop(ctx);
                await AuthService.signOut();
                router.go(AppRoutes.login);
              },
              icon: const Icon(Icons.logout_rounded, size: 16, color: Color(0xFFDC2626)),
              label: const Text(
                'Sign Out',
                style: TextStyle(
                  color: Color(0xFFDC2626),
                  fontFamily: 'ClashDisplay',
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFFECACA)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<AdminMemberRecord>>(
      valueListenable: AdminService.membersNotifier,
      builder: (context, members, _) {
        return ValueListenableBuilder<List<AdminTransaction>>(
          valueListenable: AdminService.transactionsNotifier,
          builder: (context, _, _) {
            return ValueListenableBuilder<List<AdminCheckInRecord>>(
              valueListenable: AdminService.checkInsNotifier,
              builder: (context, checkIns, _) {
                final activeCount = AdminService.activeMemberCount;
                final expiringCount = AdminService.expiringSoonCount;
                final collectedToday = AdminService.todayCollectedAmount;
                final lowStockCount = AdminService.lowStockProducts.length;
                final openWorkCount = AdminService.openWorkItems.length;

                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(19, 18, 19, 110),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Masthead
                      Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Unit45 Fitness Academy · Kochi',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontFamily: 'Satoshi',
                                    color: AdminTheme.textSecondary,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Owner overview',
                                  style: TextStyle(
                                    fontSize: 23,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'ClashDisplay',
                                    color: AdminTheme.textPrimary,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: () => _showAccountMenu(context),
                            borderRadius: BorderRadius.circular(24),
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AdminTheme.lavenderBg,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AdminTheme.heroBorder,
                                  width: 1.5,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                '45',
                                style: TextStyle(
                                  fontFamily: 'ClashDisplay',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                  color: AdminTheme.lavenderInk,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // 2. Gym overview 2x2 grid
                      const Text(
                        'GYM OVERVIEW',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Satoshi',
                          color: AdminTheme.textMuted,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: AdminStatCard(
                              label: 'ACTIVE MEMBERS',
                              value: '$activeCount',
                              onTap: () => onNavigate(1, memberFilter: 'Active'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AdminStatCard(
                              label: 'CHECK-INS TODAY',
                              value: '${checkIns.length}',
                              onTap: () => onNavigate(3, manageSection: 'attendance'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: AdminStatCard(
                              label: 'COLLECTED TODAY',
                              value: AdminService.formatCurrency(collectedToday),
                              onTap: () => onNavigate(2),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AdminStatCard(
                              label: 'EXPIRING IN 7 DAYS',
                              value: '$expiringCount',
                              onTap: () =>
                                  onNavigate(1, memberFilter: 'Expiring soon'),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // 3. Membership Renewals Hero Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: AdminTheme.renewHeroGradient,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AdminTheme.heroBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'MEMBERSHIP RENEWALS',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Satoshi',
                                color: AdminTheme.tagInk,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '$expiringCount memberships due this week',
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'ClashDisplay',
                                color: AdminTheme.heroHeading,
                              ),
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton(
                              onPressed: () =>
                                  onNavigate(1, memberFilter: 'Expiring soon'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AdminTheme.primaryPurple,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(AppRadii.full),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 11,
                                ),
                              ),
                              child: const Text(
                                'Review renewals',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'ClashDisplay',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 4. Today at the gym
                      ValueListenableBuilder<List<CoachSession>>(
                        valueListenable: CoachStudioService.sessionsNotifier,
                        builder: (context, sessions, _) {
                          final active = sessions
                              .where((s) => s.status != 'Cancelled')
                              .take(2)
                              .toList();
                          return AdminCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Today at the gym',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        fontFamily: 'ClashDisplay',
                                        color: AdminTheme.textPrimary,
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () => onNavigate(3,
                                          manageSection: 'classes'),
                                      child: const Text(
                                        'View all',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AdminTheme.linkPurple,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                if (active.isEmpty)
                                  const Text(
                                    'No sessions scheduled yet today.',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AdminTheme.textSecondary,
                                    ),
                                  )
                                else
                                  ...active.asMap().entries.map((entry) {
                                    final s = entry.value;
                                    final isLast =
                                        entry.key == active.length - 1;
                                    return Column(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 6),
                                          child: Row(
                                            children: [
                                              SizedBox(
                                                width: 56,
                                                child: Text(
                                                  s.time,
                                                  style: const TextStyle(
                                                    fontSize: 13.5,
                                                    fontWeight: FontWeight.w700,
                                                    fontFamily: 'ClashDisplay',
                                                    color: AdminTheme.textPrimary,
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      s.title.isNotEmpty
                                                          ? s.title
                                                          : s.type,
                                                      style: const TextStyle(
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontFamily:
                                                            'ClashDisplay',
                                                        color: AdminTheme
                                                            .textPrimary,
                                                      ),
                                                    ),
                                                    Text(
                                                      s.instructor ??
                                                          'Georgia Miller',
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        color: AdminTheme
                                                            .textSecondary,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (!isLast)
                                          const Divider(
                                            color: AdminTheme.border,
                                            height: 8,
                                          ),
                                      ],
                                    );
                                  }),
                              ],
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 14),

                      // 5. Attendance by hour
                      AdminCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Attendance by hour',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'ClashDisplay',
                                color: AdminTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 14),
                            AdminBarChart(data: AdminService.hourlyAttendance),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 6. Owner reports
                      AdminCard(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Owner reports',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'ClashDisplay',
                                color: AdminTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            _reportRow(
                              title: 'Analytics & reports',
                              subtitle: 'Peak hours, retention and revenue',
                              onTap: () =>
                                  onNavigate(3, manageSection: 'analytics'),
                            ),
                            const Divider(color: AdminTheme.border, height: 1),
                            _reportRow(
                              title: 'Low stock',
                              subtitle: '$lowStockCount products',
                              onTap: () =>
                                  onNavigate(3, manageSection: 'inventory'),
                            ),
                            const Divider(color: AdminTheme.border, height: 1),
                            _reportRow(
                              title: 'Maintenance due',
                              subtitle: '$openWorkCount items',
                              onTap: () =>
                                  onNavigate(3, manageSection: 'operations'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _reportRow({
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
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
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AdminTheme.textSecondary,
                    ),
                  ),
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
