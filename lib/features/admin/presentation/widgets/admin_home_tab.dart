import 'dart:convert';
import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/core/services/push_notification_service.dart';
import 'package:fitnessapp/features/super_admin/services/super_admin_service.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/core/utils/greeting_helper.dart';
import 'package:fitnessapp/features/admin/models/admin_models.dart';
import 'package:fitnessapp/features/admin/presentation/widgets/admin_ui_components.dart';
import 'package:fitnessapp/features/admin/services/admin_service.dart';
import 'package:fitnessapp/features/home/presentation/widgets/notification_icon.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/shared/widgets/app_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AdminHomeTab extends StatelessWidget {
  final void Function(int tabIndex, {String? memberFilter, String? manageSection})
      onNavigate;

  const AdminHomeTab({super.key, required this.onNavigate});

  Widget _buildAdminAvatar(String source) {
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

    if (source.isNotEmpty && source != ProfileImageService.defaultAvatar) {
      return AppNetworkImage(
        imageUrl: source,
        width: 50,
        height: 50,
        fit: BoxFit.cover,
        errorWidget: _defaultUnit45Avatar(),
      );
    }

    return _defaultUnit45Avatar();
  }

  Widget _defaultUnit45Avatar() {
    return Container(
      width: 50,
      height: 50,
      decoration: const BoxDecoration(
        color: Color(0xFF090A0B),
        shape: BoxShape.circle,
      ),
      padding: const EdgeInsets.all(9),
      child: Image.asset(
        'assets/images/unit45_emblem_white.png',
        fit: BoxFit.contain,
      ),
    );
  }

  void _showSendPushDialog(BuildContext context) {
    final titleCtrl = TextEditingController(text: 'Unit 45 Fitness');
    final bodyCtrl = TextEditingController();
    String target = 'all';
    bool sending = false;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Text('Send Push Notification'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: bodyCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Message',
                  hintText: 'e.g. Weekend HIIT class slots are open!',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: target,
                decoration: const InputDecoration(
                  labelText: 'Audience',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: const [
                  DropdownMenuItem(value: 'all', child: Text('All Users')),
                  DropdownMenuItem(value: 'member', child: Text('Clients Only')),
                  DropdownMenuItem(value: 'trainer', child: Text('Coaches Only')),
                ],
                onChanged: (v) {
                  if (v != null) setDlg(() => target = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: sending
                  ? null
                  : () async {
                      final msg = bodyCtrl.text.trim();
                      if (msg.isEmpty) return;
                      setDlg(() => sending = true);
                      final title = titleCtrl.text.trim().isEmpty
                          ? 'Unit 45 Fitness'
                          : titleCtrl.text.trim();
                      await SuperAdminService.sendPromoNotification(
                        title: title,
                        body: msg,
                        targetBranch: target == 'all' ? 'All' : target,
                      );
                      final ok = await PushNotificationService.sendPush(
                        title: title,
                        body: msg,
                        target: target == 'all' ? 'all' : 'role',
                        targetValue: target == 'all' ? null : target,
                      );
                      if (!ctx.mounted) return;
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? 'Push notification sent!'
                                : 'Saved in-app notification (no push tokens registered yet).',
                          ),
                        ),
                      );
                    },
              child: Text(sending ? 'Sending...' : 'Send'),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      titleCtrl.dispose();
      bodyCtrl.dispose();
    });
  }

  void _showAdminAlerts(BuildContext context) {
    final expiring = AdminService.expiringSoonCount;
    final lowStock = AdminService.lowStockProducts.length;
    final openWork = AdminService.openWorkItems.length;
    showAdminModal(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Club Alerts',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              fontFamily: 'ClashDisplay',
              color: AdminTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFFEF3C7),
              child: Icon(Icons.card_membership_rounded,
                  color: Color(0xFFD97706), size: 18),
            ),
            title: Text('$expiring memberships expiring in 7 days',
                style: const TextStyle(
                    fontSize: 13.5, fontWeight: FontWeight.w600)),
            onTap: () {
              Navigator.pop(ctx);
              onNavigate(1, memberFilter: 'Expiring soon');
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFEDE9FE),
              child: Icon(Icons.inventory_2_rounded,
                  color: Color(0xFF683AD1), size: 18),
            ),
            title: Text('$lowStock low-stock store items',
                style: const TextStyle(
                    fontSize: 13.5, fontWeight: FontWeight.w600)),
            onTap: () {
              Navigator.pop(ctx);
              onNavigate(3, manageSection: 'inventory');
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFFEE2E2),
              child: Icon(Icons.build_rounded,
                  color: Color(0xFFDC2626), size: 18),
            ),
            title: Text('$openWork open maintenance items',
                style: const TextStyle(
                    fontSize: 13.5, fontWeight: FontWeight.w600)),
            onTap: () {
              Navigator.pop(ctx);
              onNavigate(3, manageSection: 'operations');
            },
          ),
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
    return ValueListenableBuilder<List<AdminMemberRecord>>(
      valueListenable: AdminService.membersNotifier,
      builder: (context, members, _) {
        return ValueListenableBuilder<List<AdminTransaction>>(
          valueListenable: AdminService.transactionsNotifier,
          builder: (context, txs, _) {
            return ValueListenableBuilder<List<AdminCheckInRecord>>(
              valueListenable: AdminService.checkInsNotifier,
              builder: (context, checkIns, _) {
                final activeCount =
                    members.where((m) => m.status == 'Active').length;
                final expiringCount =
                    members.where((m) => m.status == 'Expiring soon').length;
                final collectedToday = txs
                    .where((t) => t.isToday && t.status == 'Received')
                    .fold(0, (sum, t) => sum + t.amount);
                final lowStockCount = AdminService.lowStockProducts.length;
                final openWorkCount = AdminService.openWorkItems.length;

                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Masthead (matches HomeHeader & CoachHeader style)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () => context.push(AppRoutes.adminProfile),
                            behavior: HitTestBehavior.opaque,
                            child: Row(
                              children: [
                                ValueListenableBuilder<String>(
                                  valueListenable:
                                      ProfileImageService.avatarNotifier,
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
                                        child: _buildAdminAvatar(activeAvatar),
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(timeOfDayGreeting(),
                                        style: AppTypography.bodyMedium),
                                    Text('Unit 45 Admin 👋',
                                        style: AppTypography.titleMedium),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GestureDetector(
                                onTap: () => onNavigate(3),
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.full),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x0F000000),
                                        blurRadius: 8,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                    border: Border.all(
                                        color: const Color(0xFFEDE9FE),
                                        width: 1.5),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.grid_view_rounded,
                                      size: 20,
                                      color: Color(0xFF7C3AED),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () => _showSendPushDialog(context),
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF3E8FF),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.campaign_outlined,
                                    size: 20,
                                    color: Color(0xFF7C3AED),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () => _showAdminAlerts(context),
                                child: NotificationIcon(
                                  hasNotification: expiringCount > 0 ||
                                      lowStockCount > 0 ||
                                      openWorkCount > 0,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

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

                      // 3. Membership Renewals Hero Card (dark purple & gold matching Coach Earnings / Upcoming Session)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF251738), Color(0xFF381B53)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: const Color(0xFFD4B151),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFD4B151)
                                  .withValues(alpha: 0.14),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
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
                                color: Color(0xFFF3D580),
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
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton(
                              onPressed: () =>
                                  onNavigate(1, memberFilter: 'Expiring soon'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFD4B151),
                                foregroundColor: const Color(0xFF221334),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.full),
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
                                  fontWeight: FontWeight.w700,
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
                          final now = DateTime.now();
                          final todayStr =
                              '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
                          final active = sessions
                              .where((s) =>
                                  s.status != 'Cancelled' &&
                                  (s.date.isEmpty || s.date == todayStr))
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
