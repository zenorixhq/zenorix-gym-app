import 'dart:io';
import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/core/constants/gym_branches.dart';
import 'package:fitnessapp/features/admin/models/admin_models.dart';
import 'package:fitnessapp/features/admin/presentation/widgets/admin_ui_components.dart';
import 'package:fitnessapp/features/admin/services/admin_service.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/community/models/community_post_model.dart';
import 'package:fitnessapp/features/community/presentation/widgets/community_post_card.dart';
import 'package:fitnessapp/features/community/services/community_service.dart';
import 'package:fitnessapp/features/inbody/services/inbody_service.dart';
import 'package:fitnessapp/features/trainer/data/gym_classes_data.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_post_session_dialog.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/trainer/services/gym_classes_service.dart';
import 'package:fitnessapp/shared/widgets/native_tab_transition.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class AdminManageTab extends StatefulWidget {
  final String? initialSection;
  final VoidCallback? onBackToHome;
  final ValueChanged<bool>? onSubPageChanged;

  const AdminManageTab({
    super.key,
    this.initialSection,
    this.onBackToHome,
    this.onSubPageChanged,
  });

  @override
  State<AdminManageTab> createState() => _AdminManageTabState();
}

class _AdminManageTabState extends State<AdminManageTab> {
  String? _activeSection; // null = Manage hub
  bool _lastReportedSubPage = false;
  String _analyticsRange = 'Last 7 days';
  String _staffBranchFilter = 'All Branches';
  DateTime _selectedClassDate =
      DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

  @override
  void initState() {
    super.initState();
    _activeSection = widget.initialSection;
    CommunityService.initialize();
    CommunityService.refresh();
  }

  @override
  void didUpdateWidget(AdminManageTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialSection != oldWidget.initialSection) {
      setState(() => _activeSection = widget.initialSection);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubPage = _activeSection != null;
    if (isSubPage != _lastReportedSubPage) {
      _lastReportedSubPage = isSubPage;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onSubPageChanged?.call(isSubPage);
      });
    }
    final Widget page;
    switch (_activeSection) {
      case 'community':
        page = _buildCommunitySubPage();
        break;
      case 'staff':
        page = _buildStaffSubPage();
        break;
      case 'operations':
        page = _buildOperationsSubPage();
        break;
      case 'inventory':
        page = _buildInventorySubPage();
        break;
      case 'suppliers':
        page = _buildSuppliersSubPage();
        break;
      case 'marketing':
        page = _buildMarketingSubPage();
        break;
      case 'offers':
        page = _buildOffersSubPage();
        break;
      case 'retention':
        page = _buildRetentionSubPage();
        break;
      case 'analytics':
        page = _buildAnalyticsSubPage();
        break;
      case 'classes':
        page = _buildClassesSubPage();
        break;
      case 'attendance':
        page = _buildAttendanceSubPage();
        break;
      case 'inbody':
        page = _buildInbodySyncSubPage();
        break;
      default:
        page = _buildManageHub();
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: topAlignedSwitcherLayout,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.05, 0.0),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: KeyedSubtree(
        key: ValueKey<String>(_activeSection ?? 'hub'),
        child: page,
      ),
    );
  }

  // ==================== MANAGE HUB ====================
  Widget _buildManageHub() {
    return ValueListenableBuilder<List<AdminWorkItem>>(
      valueListenable: AdminService.workItemsNotifier,
      builder: (context, _, _) {
        return ValueListenableBuilder<List<AdminInventoryProduct>>(
          valueListenable: AdminService.inventoryNotifier,
          builder: (context, _, _) {
            return ValueListenableBuilder<List<AdminCheckInRecord>>(
              valueListenable: AdminService.checkInsNotifier,
              builder: (context, checkIns, _) {
                final openWork = AdminService.openWorkItems.length;
                final lowStock = AdminService.lowStockProducts.length;
                final inactiveCount =
                    AdminService.inactiveOrChurnRiskMembers.length;

                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Manage',
                        style: TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'ClashDisplay',
                          color: AdminTheme.textPrimary,
                          letterSpacing: -0.7,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // GYM OPERATIONS panel
                      AdminCard(
                        padding: const EdgeInsets.fromLTRB(18, 16, 18, 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'GYM OPERATIONS',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AdminTheme.textMuted,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _menuRow(
                              'Gym community',
                              'Announcements & shared member feed',
                              () => setState(() => _activeSection = 'community'),
                            ),
                            _menuRow(
                              'Staff directory',
                              '${AdminService.staffNotifier.value.length} trainers & permissions',
                              () => setState(() => _activeSection = 'staff'),
                            ),
                            _menuRow(
                              'Operations',
                              '$openWork open equipment & facility items',
                              () =>
                                  setState(() => _activeSection = 'operations'),
                            ),
                            _menuRow(
                              'InBody machine sync',
                              'USB CSV import · Unmatched scans · Webhook',
                              () => setState(() => _activeSection = 'inbody'),
                            ),
                            _menuRow(
                              'Inventory & store',
                              '$lowStock low stock · Store sales & suppliers',
                              () => setState(() => _activeSection = 'inventory'),
                            ),
                            _menuRow(
                              'Marketing',
                              'Push/Email/SMS campaigns & promo codes',
                              () => setState(() => _activeSection = 'marketing'),
                            ),
                            _menuRow(
                              'Member retention',
                              '$inactiveCount churn-risk / inactive alerts',
                              () => setState(() => _activeSection = 'retention'),
                            ),
                            _menuRow(
                              'Analytics & reports',
                              'Peak hours, retention, forecast & export',
                              () => setState(() => _activeSection = 'analytics'),
                              isLast: true,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // TODAY panel
                      AdminCard(
                        padding: const EdgeInsets.fromLTRB(18, 16, 18, 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'TODAY',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AdminTheme.textMuted,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _menuRow(
                              'Classes & group sessions',
                              'Publish classes & manage gym agenda',
                              () => setState(() => _activeSection = 'classes'),
                            ),
                            _menuRow(
                              'Check-in log',
                              '${checkIns.length} check-ins today across gym zones',
                              () =>
                                  setState(() => _activeSection = 'attendance'),
                              isLast: true,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // ACCOUNT panel
                      AdminCard(
                        padding: const EdgeInsets.fromLTRB(18, 16, 18, 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'OWNER SESSION',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AdminTheme.textMuted,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _menuRow(
                              'Sign out to Login',
                              'Switch between Admin, Coach, or Member accounts',
                              () async {
                                await AuthService.signOut();
                                if (context.mounted) context.go(AppRoutes.login);
                              },
                              isLast: true,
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

  Widget _menuRow(String title, String subtitle, VoidCallback onTap,
      {bool isLast = false}) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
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
                const Icon(Icons.chevron_right_rounded,
                    color: AdminTheme.textMuted, size: 20),
              ],
            ),
          ),
        ),
        if (!isLast) const Divider(color: AdminTheme.border, height: 1),
      ],
    );
  }

  // ==================== 1. GYM COMMUNITY ====================
  Widget _buildCommunitySubPage() {
    return ValueListenableBuilder<List<CommunityPost>>(
      valueListenable: CommunityService.postsNotifier,
      builder: (context, posts, _) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AdminSubPageAppBar(
                title: 'Gym community',
                onBack: () => setState(() => _activeSection = null),
                trailing: InkWell(
                  onTap: () => context.push(AppRoutes.community),
                  child: const Text(
                    'Member feed',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AdminTheme.linkPurple,
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton.icon(
                    onPressed: _openWriteCommunityPostModal,
                    icon: const Icon(Icons.edit_note_rounded, size: 18),
                    label: const Text(
                      'Write post',
                      style: TextStyle(
                        fontFamily: 'ClashDisplay',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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
                  ),
                  TextButton(
                    onPressed: () => context.push(AppRoutes.community),
                    child: const Text(
                      'Open Full View',
                      style: TextStyle(
                        fontFamily: 'ClashDisplay',
                        fontWeight: FontWeight.w600,
                        color: AdminTheme.linkPurple,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (posts.isEmpty)
                const AdminCard(
                  child: Center(
                    child: Text(
                      'No community posts yet.',
                      style: TextStyle(color: AdminTheme.textSecondary),
                    ),
                  ),
                )
              else
                ...posts.map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: CommunityPostCard(post: p),
                    )),
            ],
          ),
        );
      },
    );
  }

  void _openWriteCommunityPostModal() {
    final msgCtrl = TextEditingController();
    final codeCtrl = TextEditingController(text: 'UNIT45ADMIN');

    showAdminModal(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Community post',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w600,
              fontFamily: 'ClashDisplay',
              color: AdminTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          const Text('Message', style: TextStyle(fontSize: 12.5, color: AdminTheme.textSecondary)),
          const SizedBox(height: 6),
          TextField(
            controller: msgCtrl,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Share a club announcement, PR shoutout, or challenge update...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)),
            ),
          ),
          const SizedBox(height: 12),
          const Text('Admin publishing code', style: TextStyle(fontSize: 12.5, color: AdminTheme.textSecondary)),
          const SizedBox(height: 6),
          TextField(
            controller: codeCtrl,
            obscureText: true,
            decoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel', style: TextStyle(color: AdminTheme.textSecondary)),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () async {
                  final text = msgCtrl.text.trim();
                  if (text.isEmpty || codeCtrl.text.trim().isEmpty) return;
                  await AdminService.publishAdminCommunityPost(text);
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Admin post published to Client & Trainer feeds!'),
                        backgroundColor: Color(0xFF10B981),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminTheme.primaryPurple,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.full)),
                ),
                child: const Text('Publish post', style: TextStyle(fontFamily: 'ClashDisplay', fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==================== 2. STAFF DIRECTORY ====================
  Widget _buildStaffSubPage() {
    return ValueListenableBuilder<List<AdminStaffMember>>(
      valueListenable: AdminService.staffNotifier,
      builder: (context, staffList, _) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AdminSubPageAppBar(
                title: 'Staff directory',
                onBack: () => setState(() => _activeSection = null),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _openInviteTrainerModal(),
                      icon: const Icon(Icons.person_add_alt_1_rounded, size: 15),
                      label: const Text(
                        'Invite trainer',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'ClashDisplay',
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AdminTheme.linkPurple,
                        side: const BorderSide(color: AdminTheme.heroBorder),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.full),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton.icon(
                      onPressed: () => _openStaffModal(),
                      icon: const Icon(Icons.add_rounded, size: 15),
                      label: const Text(
                        'Add staff',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'ClashDisplay',
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AdminTheme.primaryPurple,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.full),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: AdminCard(
                  onTap: () => context.push(AppRoutes.adminTrainersClients),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: const Color(0xFFDBEAFE),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.people_alt_rounded,
                          color: Color(0xFF2563EB),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Trainers & clients',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'ClashDisplay',
                                color: AdminTheme.textPrimary,
                              ),
                            ),
                            Text(
                              'Assign clients to trainers by gym branch',
                              style: TextStyle(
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
              ),
              ValueListenableBuilder<List<String>>(
                valueListenable: AdminService.invitedTrainerEmailsNotifier,
                builder: (context, invitedEmails, _) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: AdminCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.mark_email_read_rounded,
                                    size: 18,
                                    color: Color(0xFF683AD1),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Trainer Login Invitations',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: 'ClashDisplay',
                                      color: AdminTheme.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              InkWell(
                                onTap: () => _openInviteTrainerModal(),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF3E8FF),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.add,
                                          size: 14, color: Color(0xFF683AD1)),
                                      SizedBox(width: 4),
                                      Text(
                                        'Invite',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF683AD1),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'When trainers sign up using these emails, the app automatically identifies them as coaches with full studio access.',
                            style: TextStyle(
                                fontSize: 12, color: AdminTheme.textSecondary),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: invitedEmails.map((email) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFAF7EE),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                      color: const Color(0xFFD4B151), width: 1),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.verified,
                                        size: 14, color: Color(0xFFD4B151)),
                                    const SizedBox(width: 6),
                                    Text(
                                      email,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF251738),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    InkWell(
                                      onTap: () =>
                                          AdminService.revokeTrainerInvite(email),
                                      child: const Icon(Icons.close,
                                          size: 14, color: Color(0xFF94A3B8)),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              // Branch Filter for Staff Directory
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    'All Branches',
                    'Vyttila',
                    'M.G. Road',
                  ].map((branch) {
                    final isSelected = _staffBranchFilter == branch;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8, bottom: 12),
                      child: InkWell(
                        onTap: () =>
                            setState(() => _staffBranchFilter = branch),
                        borderRadius: BorderRadius.circular(9),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AdminTheme.primaryPurple
                                : Colors.white,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: isSelected
                                  ? AdminTheme.primaryPurple
                                  : const Color(0xFFD6D1DD),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.location_on_rounded,
                                size: 12,
                                color: isSelected
                                    ? Colors.white
                                    : (branch == 'Vyttila'
                                        ? const Color(0xFF683AD1)
                                        : (branch == 'M.G. Road'
                                            ? const Color(0xFFD4B151)
                                            : const Color(0xFF64748B))),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                branch,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'ClashDisplay',
                                  color: isSelected
                                      ? Colors.white
                                      : AdminTheme.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              ...staffList.where((s) {
                if (_staffBranchFilter != 'All Branches') {
                  final short = GymBranches.shortName(s.gymBranch);
                  if (short != _staffBranchFilter) return false;
                }
                return true;
              }).map((s) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AdminCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          s.name,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            fontFamily: 'ClashDisplay',
                                            color: AdminTheme.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 7, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: s.gymBranch
                                                    .toLowerCase()
                                                    .contains('m.g')
                                                ? const Color(0xFFFAF7EE)
                                                : const Color(0xFFF5F3FF),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            border: Border.all(
                                              color: s.gymBranch
                                                      .toLowerCase()
                                                      .contains('m.g')
                                                  ? const Color(0xFFD4B151)
                                                  : const Color(0xFFC4B5FD),
                                              width: 0.8,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.location_on_rounded,
                                                size: 11,
                                                color: s.gymBranch
                                                        .toLowerCase()
                                                        .contains('m.g')
                                                    ? const Color(0xFFD4B151)
                                                    : const Color(0xFF7C3AED),
                                              ),
                                              const SizedBox(width: 3),
                                              Text(
                                                GymBranches.shortName(
                                                    s.gymBranch),
                                                style: TextStyle(
                                                  fontSize: 10.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: s.gymBranch
                                                          .toLowerCase()
                                                          .contains('m.g')
                                                      ? const Color(0xFF854D0E)
                                                      : const Color(0xFF5B21B6),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${s.role} · ${s.sessionsDelivered} sessions delivered',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: AdminTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (s.role == 'Trainer')
                                TextButton(
                                  onPressed: () => _openAssignClientsModal(s),
                                  child: const Text(
                                    'Assign clients',
                                    style: TextStyle(
                                      color: Color(0xFF7C3AED),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              TextButton(
                                onPressed: () => _openStaffModal(existing: s),
                                child: const Text(
                                  'Edit',
                                  style: TextStyle(
                                    color: AdminTheme.linkPurple,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: s.permissions
                                .map((p) => AdminTagPill(text: p))
                                .toList(),
                          ),
                          const SizedBox(height: 10),
                          const Divider(color: AdminTheme.border, height: 1),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Assigned members: ${s.assignedMembers} · Today: ${s.isPresentToday ? 'Present' : 'Absent'}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AdminTheme.textSecondary,
                                ),
                              ),
                              InkWell(
                                onTap: () =>
                                    AdminService.toggleStaffAttendance(s.id),
                                child: Text(
                                  s.isPresentToday
                                      ? 'Mark absent'
                                      : 'Mark present',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: AdminTheme.linkPurple,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )),
            ],
          ),
        );
      },
    );
  }

  void _openAssignClientsModal(AdminStaffMember trainer) {
    final trainerBranch = GymBranches.shortName(trainer.gymBranch);
    showAdminModal(
      context: context,
      builder: (ctx) => ValueListenableBuilder<List<AdminMemberRecord>>(
        valueListenable: AdminService.membersNotifier,
        builder: (context, members, _) {
          final branchMembers = members
              .where((m) => GymBranches.shortName(m.gymBranch) == trainerBranch)
              .toList();
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Assign Clients · ${trainer.name}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'ClashDisplay',
                  color: AdminTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Showing $trainerBranch branch members only',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AdminTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              if (branchMembers.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'No members found in this gym branch.',
                    style: TextStyle(color: AdminTheme.textSecondary),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 320),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: branchMembers.length,
                    separatorBuilder: (_, _) =>
                        const Divider(color: AdminTheme.border, height: 1),
                    itemBuilder: (_, idx) {
                      final m = branchMembers[idx];
                      final isAssigned = m.assignedTrainer == trainer.name;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          m.name,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'ClashDisplay',
                          ),
                        ),
                        subtitle: Text(
                          isAssigned
                              ? 'Assigned to ${trainer.name}'
                              : 'Current coach: ${m.assignedTrainer}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isAssigned
                                ? const Color(0xFF7C3AED)
                                : AdminTheme.textSecondary,
                          ),
                        ),
                        trailing: isAssigned
                            ? const Chip(
                                label: Text(
                                  'Assigned',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF7C3AED),
                                  ),
                                ),
                                backgroundColor: Color(0xFFEDE9FE),
                                side: BorderSide.none,
                              )
                            : TextButton(
                                onPressed: () async {
                                  await AdminService.assignMemberTrainer(
                                    memberId: m.id,
                                    trainerName: trainer.name,
                                  );
                                },
                                child: const Text(
                                  'Assign',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AdminTheme.linkPurple,
                                  ),
                                ),
                              ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Done'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openInviteTrainerModal() {
    final emailCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    String branch = GymBranches.vyttila;

    showAdminModal(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Invite / Pre-register Trainer',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w600,
                fontFamily: 'ClashDisplay',
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Enter the trainer\'s email address. When they open the app and sign up with this email, the app will auto-recognize them as a trainer.',
              style: TextStyle(fontSize: 12.5, color: AdminTheme.textSecondary),
            ),
            const SizedBox(height: 14),
            const Text('Trainer email *',
                style: TextStyle(fontSize: 12.5, color: AdminTheme.textSecondary)),
            const SizedBox(height: 6),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: 'coach@unit45gym.com',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Trainer name (optional)',
                style: TextStyle(fontSize: 12.5, color: AdminTheme.textSecondary)),
            const SizedBox(height: 6),
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                hintText: 'e.g. Sam Wilson',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Assigned Gym Location',
                style: TextStyle(fontSize: 12.5, color: AdminTheme.textSecondary)),
            const SizedBox(height: 6),
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: const Color(0xFFD6D1DD)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: branch,
                  isExpanded: true,
                  items: GymBranches.all.map((b) {
                    return DropdownMenuItem(
                      value: b,
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_on_rounded,
                            size: 16,
                            color: b.contains('M.G')
                                ? const Color(0xFFD4B151)
                                : const Color(0xFF683AD1),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              b,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => branch = v);
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () async {
                    final email = emailCtrl.text.trim();
                    if (email.isEmpty || !email.contains('@')) return;

                    // Bug 3 fix: check for duplicate before registering
                    if (AdminService.isInvitedTrainerEmail(email)) {
                      if (ctx.mounted) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          SnackBar(
                            content: Text(
                                '⚠️ $email is already pre-registered as a trainer.'),
                            backgroundColor: Colors.orange.shade700,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                      return;
                    }

                    await AdminService.inviteTrainerEmail(email);

                    final name = nameCtrl.text.trim();
                    if (name.isNotEmpty) {
                      await AdminService.addOrUpdateStaff(
                        AdminStaffMember(
                          id: 'st_${DateTime.now().millisecondsSinceEpoch}',
                          name: name,
                          role: 'Trainer',
                          sessionsDelivered: 0,
                          assignedMembers: 0,
                          isPresentToday: true,
                          permissions: const ['Member directory', 'Schedule'],
                          gymBranch: branch,
                        ),
                      );
                    }

                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                      // Bug 2 fix: show success confirmation after modal closes
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              '✅ Coach $email has been pre-registered. They will be recognised as a trainer when they sign up.'),
                          backgroundColor: AdminTheme.primaryPurple,
                          behavior: SnackBarBehavior.floating,
                          duration: const Duration(seconds: 4),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminTheme.primaryPurple,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.full)),
                  ),
                  child: const Text('Assign & Invite',
                      style: TextStyle(
                          fontFamily: 'ClashDisplay', fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openStaffModal({AdminStaffMember? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    var role = existing?.role ?? 'Trainer';
    var branch = existing?.gymBranch ?? GymBranches.vyttila;
    final selectedPerms = Set<String>.from(
      existing?.permissions ?? const ['Member directory', 'Schedule'],
    );
    const allPerms = [
      'Member directory',
      'Schedule',
      'Finance reports',
      'Operations',
    ];

    showAdminModal(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              existing == null ? 'Add staff' : 'Edit staff',
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w600,
                fontFamily: 'ClashDisplay',
              ),
            ),
            const SizedBox(height: 14),
            const Text('Staff name', style: TextStyle(fontSize: 12.5, color: AdminTheme.textSecondary)),
            const SizedBox(height: 6),
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Role', style: TextStyle(fontSize: 12.5, color: AdminTheme.textSecondary)),
            const SizedBox(height: 6),
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: const Color(0xFFD6D1DD)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: role,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: 'Trainer', child: Text('Trainer')),
                    DropdownMenuItem(value: 'Front desk', child: Text('Front desk')),
                    DropdownMenuItem(value: 'Manager', child: Text('Manager')),
                  ],
                  onChanged: (v) {
                    if (v != null) setModalState(() => role = v);
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Assigned Gym Location',
                style: TextStyle(fontSize: 12.5, color: AdminTheme.textSecondary)),
            const SizedBox(height: 6),
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: const Color(0xFFD6D1DD)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: branch,
                  isExpanded: true,
                  items: GymBranches.all.map((b) {
                    return DropdownMenuItem(
                      value: b,
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_on_rounded,
                            size: 16,
                            color: b.contains('M.G')
                                ? const Color(0xFFD4B151)
                                : const Color(0xFF683AD1),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              b,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => branch = v);
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Role permissions', style: TextStyle(fontSize: 12.5, color: AdminTheme.textSecondary)),
            ...allPerms.map((p) => CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  value: selectedPerms.contains(p),
                  activeColor: AdminTheme.primaryPurple,
                  title: Text(p, style: const TextStyle(fontSize: 13.5)),
                  onChanged: (checked) {
                    setModalState(() {
                      if (checked == true) {
                        selectedPerms.add(p);
                      } else {
                        selectedPerms.remove(p);
                      }
                    });
                  },
                )),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () async {
                    final name = nameCtrl.text.trim();
                    if (name.isEmpty) return;
                    await AdminService.addOrUpdateStaff(
                      AdminStaffMember(
                        id: existing?.id ?? 'st_${DateTime.now().millisecondsSinceEpoch}',
                        name: name,
                        role: role,
                        sessionsDelivered: existing?.sessionsDelivered ?? 0,
                        assignedMembers: existing?.assignedMembers ?? 0,
                        isPresentToday: existing?.isPresentToday ?? true,
                        permissions: selectedPerms.toList(),
                        gymBranch: branch,
                      ),
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminTheme.primaryPurple,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.full)),
                  ),
                  child: const Text('Save', style: TextStyle(fontFamily: 'ClashDisplay', fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 3. OPERATIONS ====================
  Widget _buildOperationsSubPage() {
    return ValueListenableBuilder<List<AdminWorkItem>>(
      valueListenable: AdminService.workItemsNotifier,
      builder: (context, items, _) {
        final open = items.where((w) => !w.isCompleted).toList();
        final done = items.where((w) => w.isCompleted).toList();
        final usage = AdminService.floorUsageByZone;

        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AdminSubPageAppBar(
                title: 'Operations',
                onBack: () => setState(() => _activeSection = null),
                trailing: InkWell(
                  onTap: _openLogWorkItemModal,
                  child: const Text(
                    'Log work item',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AdminTheme.linkPurple,
                    ),
                  ),
                ),
              ),
              AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'OPEN',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AdminTheme.textMuted, letterSpacing: 0.8),
                    ),
                    const SizedBox(height: 8),
                    if (open.isEmpty)
                      const Text('No open items.', style: TextStyle(color: AdminTheme.textSecondary))
                    else
                      ...open.map((w) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        w.title,
                                        style: const TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w600,
                                          fontFamily: 'ClashDisplay',
                                        ),
                                      ),
                                      Text(
                                        '${w.type} · ${w.location} · ${w.dueDate}',
                                        style: const TextStyle(fontSize: 12, color: AdminTheme.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                InkWell(
                                  onTap: () => AdminService.resolveWorkItem(w.id),
                                  child: const Text(
                                    'Resolve',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AdminTheme.linkPurple,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'COMPLETED',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AdminTheme.textMuted, letterSpacing: 0.8),
                    ),
                    const SizedBox(height: 8),
                    if (done.isEmpty)
                      const Text('No items.', style: TextStyle(color: AdminTheme.textSecondary))
                    else
                      ...done.map((w) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${w.title} · ${w.location}',
                                    style: const TextStyle(fontSize: 13.5, color: AdminTheme.textSecondary),
                                  ),
                                ),
                              ],
                            ),
                          )),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'FLOOR USAGE · CHECK-INS TODAY',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AdminTheme.textMuted, letterSpacing: 0.8),
                    ),
                    const SizedBox(height: 10),
                    ...usage.entries.map((e) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(e.key, style: const TextStyle(fontSize: 13.5, color: AdminTheme.textSecondary)),
                              Text(
                                '${e.value}',
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, fontFamily: 'ClashDisplay'),
                              ),
                            ],
                          ),
                        )),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openLogWorkItemModal() {
    final titleCtrl = TextEditingController();
    final dueCtrl = TextEditingController(text: '30 Nov 2026');
    var type = 'Maintenance';
    var location = 'Strength floor';

    showAdminModal(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Log work item', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, fontFamily: 'ClashDisplay')),
            const SizedBox(height: 14),
            const Text('Equipment, issue or feedback', style: TextStyle(fontSize: 12.5, color: AdminTheme.textSecondary)),
            const SizedBox(height: 6),
            TextField(
              controller: titleCtrl,
              decoration: InputDecoration(
                hintText: 'e.g. Treadmill belt lubrication',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Type', style: TextStyle(fontSize: 12.5, color: AdminTheme.textSecondary)),
            const SizedBox(height: 6),
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(11), border: Border.all(color: const Color(0xFFD6D1DD))),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: type,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: 'Maintenance', child: Text('Maintenance')),
                    DropdownMenuItem(value: 'Member feedback', child: Text('Member feedback')),
                    DropdownMenuItem(value: 'Facility issue', child: Text('Facility issue')),
                  ],
                  onChanged: (v) { if (v != null) setModalState(() => type = v); },
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Location', style: TextStyle(fontSize: 12.5, color: AdminTheme.textSecondary)),
            const SizedBox(height: 6),
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(11), border: Border.all(color: const Color(0xFFD6D1DD))),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: location,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: 'Strength floor', child: Text('Strength floor')),
                    DropdownMenuItem(value: 'Cardio zone', child: Text('Cardio zone')),
                    DropdownMenuItem(value: 'Studio', child: Text('Studio')),
                  ],
                  onChanged: (v) { if (v != null) setModalState(() => location = v); },
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Due date', style: TextStyle(fontSize: 12.5, color: AdminTheme.textSecondary)),
            const SizedBox(height: 6),
            TextField(
              controller: dueCtrl,
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () async {
                    if (titleCtrl.text.trim().isEmpty) return;
                    await AdminService.logWorkItem(
                      title: titleCtrl.text.trim(),
                      type: type,
                      location: location,
                      dueDate: dueCtrl.text.trim(),
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminTheme.primaryPurple,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.full)),
                  ),
                  child: const Text('Save', style: TextStyle(fontFamily: 'ClashDisplay', fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 4. INVENTORY & STORE ====================
  Widget _buildInventorySubPage() {
    return ValueListenableBuilder<List<AdminInventoryProduct>>(
      valueListenable: AdminService.inventoryNotifier,
      builder: (context, products, _) {
        final storeRevenue = AdminService.revenueBySource['Store'] ?? 0;

        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AdminSubPageAppBar(
                title: 'Inventory & store',
                onBack: () => setState(() => _activeSection = null),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: _openAddProductModal,
                      child: const Text('Add product', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AdminTheme.linkPurple)),
                    ),
                    const SizedBox(width: 10),
                    InkWell(
                      onTap: () => setState(() => _activeSection = 'suppliers'),
                      child: const Text('Suppliers', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AdminTheme.linkPurple)),
                    ),
                  ],
                ),
              ),
              ...products.map((p) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AdminCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  p.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'ClashDisplay',
                                  ),
                                ),
                              ),
                              if (p.isLowStock) const AdminTagPill(text: 'Low stock'),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'On hand: ${p.stock} · Unit price: ${AdminService.formatCurrency(p.unitPrice)}',
                            style: const TextStyle(fontSize: 13, color: AdminTheme.textSecondary),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Supplier: ${p.supplierName}',
                            style: const TextStyle(fontSize: 12, color: AdminTheme.textMuted),
                          ),
                          const SizedBox(height: 10),
                          InkWell(
                            onTap: () => _openStockMovementModal(p),
                            child: const Text(
                              'Receive or sell',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AdminTheme.linkPurple,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )),
              AdminCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'STORE SALES',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AdminTheme.textMuted, letterSpacing: 0.8),
                    ),
                    Text(
                      'Net sales: ${AdminService.formatCurrency(storeRevenue)}',
                      style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, fontFamily: 'ClashDisplay'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openAddProductModal() {
    final nameCtrl = TextEditingController();
    final stockCtrl = TextEditingController(text: '10');
    final priceCtrl = TextEditingController(text: '500');
    final suppliers = AdminService.suppliersNotifier.value;
    var supplierName = suppliers.isNotEmpty ? suppliers.first.name : 'Kochi Fitness Supply';

    showAdminModal(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add product', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, fontFamily: 'ClashDisplay')),
            const SizedBox(height: 12),
            TextField(controller: nameCtrl, decoration: InputDecoration(labelText: 'Product name', border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)))),
            const SizedBox(height: 10),
            TextField(controller: stockCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Initial stock', border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)))),
            const SizedBox(height: 10),
            TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Unit price (₹)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)))),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: supplierName,
              decoration: InputDecoration(labelText: 'Supplier', border: OutlineInputBorder(borderRadius: BorderRadius.circular(11))),
              items: suppliers.map((s) => DropdownMenuItem(value: s.name, child: Text(s.name))).toList(),
              onChanged: (v) { if (v != null) setModalState(() => supplierName = v); },
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () async {
                    if (nameCtrl.text.trim().isEmpty) return;
                    await AdminService.addInventoryProduct(
                      AdminInventoryProduct(
                        id: 'inv_${DateTime.now().millisecondsSinceEpoch}',
                        name: nameCtrl.text.trim(),
                        stock: int.tryParse(stockCtrl.text) ?? 0,
                        unitPrice: int.tryParse(priceCtrl.text) ?? 0,
                        supplierName: supplierName,
                      ),
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AdminTheme.primaryPurple, foregroundColor: Colors.white, elevation: 0),
                  child: const Text('Save'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openStockMovementModal(AdminInventoryProduct product) {
    var isSale = false;
    final qtyCtrl = TextEditingController(text: '2');
    final members = AdminService.membersNotifier.value;
    var memberName = members.isNotEmpty ? members.first.name : 'Anagh Sanil';

    showAdminModal(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Stock movement · ${product.name}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, fontFamily: 'ClashDisplay')),
            const SizedBox(height: 12),
            DropdownButtonFormField<bool>(
              initialValue: isSale,
              decoration: InputDecoration(labelText: 'Movement type', border: OutlineInputBorder(borderRadius: BorderRadius.circular(11))),
              items: const [
                DropdownMenuItem(value: false, child: Text('Receive stock')),
                DropdownMenuItem(value: true, child: Text('Record sale')),
              ],
              onChanged: (v) { if (v != null) setModalState(() => isSale = v); },
            ),
            const SizedBox(height: 10),
            TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Quantity', border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)))),
            if (isSale) ...[
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: memberName,
                decoration: InputDecoration(labelText: 'Member', border: OutlineInputBorder(borderRadius: BorderRadius.circular(11))),
                items: members.map((m) => DropdownMenuItem(value: m.name, child: Text(m.name))).toList(),
                onChanged: (v) { if (v != null) setModalState(() => memberName = v); },
              ),
            ],
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () async {
                    final qty = int.tryParse(qtyCtrl.text) ?? 1;
                    await AdminService.recordStockMovement(
                      productId: product.id,
                      isSale: isSale,
                      quantity: qty,
                      memberName: memberName,
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AdminTheme.primaryPurple, foregroundColor: Colors.white, elevation: 0),
                  child: const Text('Apply'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuppliersSubPage() {
    return ValueListenableBuilder<List<AdminSupplier>>(
      valueListenable: AdminService.suppliersNotifier,
      builder: (context, suppliers, _) {
        final products = AdminService.inventoryNotifier.value;
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AdminSubPageAppBar(
                title: 'Suppliers',
                onBack: () => setState(() => _activeSection = 'inventory'),
                trailing: InkWell(
                  onTap: _openAddSupplierModal,
                  child: const Text('Add supplier', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AdminTheme.linkPurple)),
                ),
              ),
              ...suppliers.map((s) {
                final count = products.where((p) => p.supplierName == s.name).length;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AdminCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, fontFamily: 'ClashDisplay')),
                        const SizedBox(height: 4),
                        Text('$count products · ${s.category} · ${s.contact}', style: const TextStyle(fontSize: 12.5, color: AdminTheme.textSecondary)),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _openAddSupplierModal() {
    final nameCtrl = TextEditingController();
    final contactCtrl = TextEditingController(text: '+91 98450 11002');
    showAdminModal(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Add supplier', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, fontFamily: 'ClashDisplay')),
          const SizedBox(height: 12),
          TextField(controller: nameCtrl, decoration: InputDecoration(labelText: 'Supplier name', border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)))),
          const SizedBox(height: 10),
          TextField(controller: contactCtrl, decoration: InputDecoration(labelText: 'Phone / Contact', border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)))),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () async {
                  if (nameCtrl.text.trim().isEmpty) return;
                  await AdminService.addSupplier(AdminSupplier(
                    id: 'sup_${DateTime.now().millisecondsSinceEpoch}',
                    name: nameCtrl.text.trim(),
                    contact: contactCtrl.text.trim(),
                  ));
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                style: ElevatedButton.styleFrom(backgroundColor: AdminTheme.primaryPurple, foregroundColor: Colors.white),
                child: const Text('Save'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==================== 5. MARKETING & OFFERS ====================
  Widget _buildMarketingSubPage() {
    return ValueListenableBuilder<List<AdminCampaignDraft>>(
      valueListenable: AdminService.campaignsNotifier,
      builder: (context, campaigns, _) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AdminSubPageAppBar(
                title: 'Marketing',
                onBack: () => setState(() => _activeSection = null),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () => _openCreateCampaignModal(),
                      child: const Text('New draft', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AdminTheme.linkPurple)),
                    ),
                    const SizedBox(width: 10),
                    InkWell(
                      onTap: () => setState(() => _activeSection = 'offers'),
                      child: const Text('Promo codes', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AdminTheme.linkPurple)),
                    ),
                  ],
                ),
              ),
              AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'CAMPAIGN DRAFTS & BROADCASTS',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AdminTheme.textMuted, letterSpacing: 0.8),
                    ),
                    const SizedBox(height: 10),
                    if (campaigns.isEmpty)
                      const Text('No drafts yet.', style: TextStyle(color: AdminTheme.textSecondary))
                    else
                      ...campaigns.map((c) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        c.title,
                                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, fontFamily: 'ClashDisplay'),
                                      ),
                                    ),
                                    AdminTagPill(
                                      text: c.isSent ? 'Broadcast Sent' : c.channel,
                                      bgColor: c.isSent ? const Color(0xFFDCFCE7) : AdminTheme.tagBg,
                                      textColor: c.isSent ? const Color(0xFF15803D) : AdminTheme.tagInk,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text('${c.audience}${c.offerCode.isNotEmpty ? ' · Code ${c.offerCode}' : ''}', style: const TextStyle(fontSize: 12, color: AdminTheme.textSecondary)),
                                const SizedBox(height: 4),
                                Text(c.message, style: const TextStyle(fontSize: 13, color: AdminTheme.textPrimary)),
                                if (!c.isSent) ...[
                                  const SizedBox(height: 6),
                                  InkWell(
                                    onTap: () => AdminService.sendCampaignDraft(c.id),
                                    child: const Text('Send broadcast', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AdminTheme.linkPurple)),
                                  ),
                                ],
                                const Divider(color: AdminTheme.border, height: 18),
                              ],
                            ),
                          )),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openCreateCampaignModal({String? prefillTitle, String? prefillAudience, String? prefillMsg}) {
    final titleCtrl = TextEditingController(text: prefillTitle ?? '');
    final msgCtrl = TextEditingController(text: prefillMsg ?? '');
    final offerCtrl = TextEditingController();
    var channel = 'Push notification';
    var audience = prefillAudience ?? 'All members';

    showAdminModal(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Create campaign draft', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, fontFamily: 'ClashDisplay')),
            const SizedBox(height: 12),
            TextField(controller: titleCtrl, decoration: InputDecoration(labelText: 'Campaign title', border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)))),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: channel,
              decoration: InputDecoration(labelText: 'Channel', border: OutlineInputBorder(borderRadius: BorderRadius.circular(11))),
              items: const [
                DropdownMenuItem(value: 'Push notification', child: Text('Push notification')),
                DropdownMenuItem(value: 'Email', child: Text('Email')),
                DropdownMenuItem(value: 'SMS', child: Text('SMS')),
                DropdownMenuItem(value: 'Social media', child: Text('Social media')),
              ],
              onChanged: (v) { if (v != null) setModalState(() => channel = v); },
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: audience,
              decoration: InputDecoration(labelText: 'Audience', border: OutlineInputBorder(borderRadius: BorderRadius.circular(11))),
              items: const [
                DropdownMenuItem(value: 'All members', child: Text('All members')),
                DropdownMenuItem(value: 'Expiring soon', child: Text('Expiring soon')),
                DropdownMenuItem(value: 'Inactive 30d+', child: Text('Inactive 30d+')),
              ],
              onChanged: (v) { if (v != null) setModalState(() => audience = v); },
            ),
            const SizedBox(height: 10),
            TextField(controller: offerCtrl, decoration: InputDecoration(labelText: 'Promo code (optional)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)))),
            const SizedBox(height: 10),
            TextField(controller: msgCtrl, maxLines: 3, decoration: InputDecoration(labelText: 'Message', border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)))),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () async {
                    if (titleCtrl.text.trim().isEmpty || msgCtrl.text.trim().isEmpty) return;
                    await AdminService.createCampaignDraft(
                      title: titleCtrl.text.trim(),
                      channel: channel,
                      audience: audience,
                      offerCode: offerCtrl.text.trim(),
                      message: msgCtrl.text.trim(),
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AdminTheme.primaryPurple, foregroundColor: Colors.white),
                  child: const Text('Save draft'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOffersSubPage() {
    return ValueListenableBuilder<List<AdminPromoOffer>>(
      valueListenable: AdminService.offersNotifier,
      builder: (context, offers, _) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AdminSubPageAppBar(
                title: 'Offers',
                onBack: () => setState(() => _activeSection = 'marketing'),
                trailing: InkWell(
                  onTap: _openCreateOfferModal,
                  child: const Text('Create offer', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AdminTheme.linkPurple)),
                ),
              ),
              if (offers.isEmpty)
                const AdminCard(
                  child: Text('No offers created.', style: TextStyle(color: AdminTheme.textSecondary)),
                )
              else
                ...offers.map((o) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: AdminCard(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(o.code, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'ClashDisplay')),
                                Text('Valid through ${o.validThrough}', style: const TextStyle(fontSize: 12, color: AdminTheme.textSecondary)),
                              ],
                            ),
                            AdminTagPill(text: '${o.discountPercent}% OFF'),
                          ],
                        ),
                      ),
                    )),
            ],
          ),
        );
      },
    );
  }

  void _openCreateOfferModal() {
    final codeCtrl = TextEditingController();
    final discountCtrl = TextEditingController(text: '15');
    final validCtrl = TextEditingController(text: '31 Dec 2026');

    showAdminModal(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Create offer', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, fontFamily: 'ClashDisplay')),
          const SizedBox(height: 12),
          TextField(controller: codeCtrl, decoration: InputDecoration(labelText: 'Promo code (e.g. UNIT45WIN)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)))),
          const SizedBox(height: 10),
          TextField(controller: discountCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Discount (%)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)))),
          const SizedBox(height: 10),
          TextField(controller: validCtrl, decoration: InputDecoration(labelText: 'Valid through', border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)))),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () async {
                  if (codeCtrl.text.trim().isEmpty) return;
                  await AdminService.createPromoOffer(AdminPromoOffer(
                    id: 'off_${DateTime.now().millisecondsSinceEpoch}',
                    code: codeCtrl.text.trim().toUpperCase(),
                    discountPercent: int.tryParse(discountCtrl.text) ?? 15,
                    validThrough: validCtrl.text.trim(),
                  ));
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                style: ElevatedButton.styleFrom(backgroundColor: AdminTheme.primaryPurple, foregroundColor: Colors.white),
                child: const Text('Save offer'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==================== 6. MEMBER RETENTION ====================
  Widget _buildRetentionSubPage() {
    return ValueListenableBuilder<List<AdminMemberRecord>>(
      valueListenable: AdminService.membersNotifier,
      builder: (context, _, _) {
        final inactive = AdminService.inactiveOrChurnRiskMembers;
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AdminSubPageAppBar(
                title: 'Member retention',
                onBack: () => setState(() => _activeSection = null),
              ),
              AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${inactive.length} inactive members',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, fontFamily: 'ClashDisplay'),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'No check-in for 30 days or more.',
                      style: TextStyle(fontSize: 13, color: AdminTheme.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () {
                        setState(() => _activeSection = 'marketing');
                        _openCreateCampaignModal(
                          prefillTitle: 'Win-back Member Pass',
                          prefillAudience: 'Inactive 30d+',
                          prefillMsg: 'We miss seeing you on the Unit 45 floor! Come back this week for a complimentary 1-on-1 check-in.',
                        );
                      },
                      child: const Text(
                        'Create win-back draft',
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AdminTheme.linkPurple),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'FOLLOW-UP LIST',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AdminTheme.textMuted, letterSpacing: 0.8),
                    ),
                    const SizedBox(height: 10),
                    if (inactive.isEmpty)
                      const Text('All members are active!', style: TextStyle(color: AdminTheme.textSecondary))
                    else
                      ...inactive.map((m) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(m.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, fontFamily: 'ClashDisplay')),
                                      Text('Last visit · ${m.lastVisitDate} (${m.status})', style: const TextStyle(fontSize: 12, color: AdminTheme.textSecondary)),
                                    ],
                                  ),
                                ),
                                InkWell(
                                  onTap: () => AdminService.markChurnReviewed(m.id),
                                  child: Text(
                                    m.churnReviewed ? 'Reviewed ✓' : 'Mark reviewed',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: m.churnReviewed ? const Color(0xFF15803D) : AdminTheme.linkPurple,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ==================== 7. ANALYTICS & REPORTS ====================
  Widget _buildAnalyticsSubPage() {
    return ValueListenableBuilder<List<AdminCheckInRecord>>(
      valueListenable: AdminService.checkInsNotifier,
      builder: (context, checkIns, _) {
        return ValueListenableBuilder<List<AdminMemberRecord>>(
          valueListenable: AdminService.membersNotifier,
          builder: (context, members, _) {
            return ValueListenableBuilder<List<AdminTransaction>>(
              valueListenable: AdminService.transactionsNotifier,
              builder: (context, txs, _) {
                // ── Real computed data ────────────────────────────────────────
                final totalCheckIns = checkIns.length;

                // Active = membership not Expired
                final activeMembers = members.where((m) => m.status == 'Active').length;
                final totalMembers = members.length;

                // Retention = active members / total * 100  (clamped 0–100)
                final retentionPct = totalMembers > 0
                    ? ((activeMembers / totalMembers) * 100).round().clamp(0, 100)
                    : 0;

                // Churn-risk count (inactive 30d+)
                final churnRisk = members
                    .where((m) => m.daysSinceLastVisit >= 30 || m.status == 'Expired')
                    .length;

                // Busiest hour from real check-in data
                final hourly = AdminService.hourlyAttendance;
                final busiestHour = hourly.entries.isEmpty
                    ? '08:00'
                    : hourly.entries
                        .reduce((a, b) => a.value >= b.value ? a : b)
                        .key;

                // Weekly chart: group today's check-ins by hour bucket (Mon–Sun style labels)
                // Since check-ins only have time (not full dates), build real hourly bar chart
                final weeklyData = Map<String, int>.fromEntries(
                  hourly.entries.map((e) => MapEntry(e.key.substring(0, 5), e.value)),
                );

                // 30-day revenue forecast: based on actual average daily collection × 30
                final totalRevenue = txs
                    .where((t) => t.status == 'Received')
                    .fold(0, (sum, t) => sum + t.amount);
                final daysSinceFirst = txs.isEmpty ? 1 : 30; // rolling window
                final dailyAvg = totalRevenue ~/ daysSinceFirst;
                final forecastRevenue = dailyAvg * 30;

                // Revenue per active member
                final revPerMember = activeMembers > 0
                    ? totalRevenue ~/ activeMembers
                    : 0;

                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AdminSubPageAppBar(
                        title: 'Analytics & reports',
                        onBack: () => setState(() => _activeSection = null),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Range picker kept for UX — values always live
                          Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(color: const Color(0xFFD6D1DD)),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _analyticsRange,
                                items: const [
                                  DropdownMenuItem(value: 'Last 7 days', child: Text('Last 7 days')),
                                  DropdownMenuItem(value: 'Last 28 days', child: Text('Last 28 days')),
                                ],
                                onChanged: (v) {
                                  if (v != null) setState(() => _analyticsRange = v);
                                },
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => _exportAnalyticsCsv(
                              checkInsCount: totalCheckIns,
                              retentionPct: retentionPct,
                              activeMembers: activeMembers,
                              totalMembers: totalMembers,
                              churnRisk: churnRisk,
                              busiestHour: busiestHour,
                              forecastRevenue: forecastRevenue,
                              revPerMember: revPerMember,
                              hourly: hourly,
                            ),
                            child: const Text('Export report',
                                style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AdminTheme.linkPurple)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // FOOTFALL card
                      AdminCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('FOOTFALL',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AdminTheme.textMuted,
                                    letterSpacing: 0.8)),
                            const SizedBox(height: 10),
                            _kv('Total check-ins recorded', '$totalCheckIns'),
                            const Divider(color: AdminTheme.border, height: 18),
                            _kv('Active members', '$activeMembers / $totalMembers'),
                            const Divider(color: AdminTheme.border, height: 18),
                            _kv('Busiest hour', busiestHour),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // RETENTION card
                      AdminCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('RETENTION',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AdminTheme.textMuted,
                                    letterSpacing: 0.8)),
                            const SizedBox(height: 10),
                            _kv('Active member rate', '$retentionPct%'),
                            const Divider(color: AdminTheme.border, height: 18),
                            _kv('Churn-risk members (30d+ inactive)', '$churnRisk'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 30-DAY FORECAST card
                      AdminCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('30-DAY COLLECTIONS FORECAST',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AdminTheme.textMuted,
                                    letterSpacing: 0.8)),
                            const SizedBox(height: 10),
                            _kv('Total collected (all time)', AdminService.formatCurrency(totalRevenue)),
                            const Divider(color: AdminTheme.border, height: 18),
                            _kv('Projected 30-day collections', AdminService.formatCurrency(forecastRevenue)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // CLIENT VALUE card
                      AdminCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('CLIENT VALUE',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AdminTheme.textMuted,
                                    letterSpacing: 0.8)),
                            const SizedBox(height: 10),
                            _kv('Revenue per active member', AdminService.formatCurrency(revPerMember)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // HOURLY CHECK-INS bar chart
                      AdminCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('CHECK-INS BY HOUR (TODAY)',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AdminTheme.textMuted,
                                    letterSpacing: 0.8)),
                            const SizedBox(height: 12),
                            AdminBarChart(data: weeklyData),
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

  /// Exports a real .csv file with analytics data and shares it via share_plus.
  Future<void> _exportAnalyticsCsv({
    required int checkInsCount,
    required int retentionPct,
    required int activeMembers,
    required int totalMembers,
    required int churnRisk,
    required String busiestHour,
    required int forecastRevenue,
    required int revPerMember,
    required Map<String, int> hourly,
  }) async {
    final now = DateTime.now();
    final dateStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final lines = [
      'Unit 45 Analytics Report — $_analyticsRange — $dateStr',
      '',
      'Metric,Value',
      'Total check-ins recorded,$checkInsCount',
      'Active members,$activeMembers',
      'Total members,$totalMembers',
      'Retention rate (active/total),$retentionPct%',
      'Churn-risk members (30d+ inactive),$churnRisk',
      'Busiest hour,$busiestHour',
      'Total revenue collected,${AdminService.formatCurrency(AdminService.transactionsNotifier.value.where((t) => t.status == "Received").fold(0, (s, t) => s + t.amount))}',
      'Projected 30-day collections,${AdminService.formatCurrency(forecastRevenue)}',
      'Revenue per active member,${AdminService.formatCurrency(revPerMember)}',
      '',
      'Hour,Check-ins',
      ...hourly.entries.map((e) => '${e.key},${e.value}'),
    ].join('\n');

    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/unit45_analytics_$dateStr.csv');
      await file.writeAsString(lines);
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'text/csv')],
        subject: 'Unit 45 Analytics Report — $dateStr',
      );
    } catch (_) {
      // Fallback: copy to clipboard
      await Clipboard.setData(ClipboardData(text: lines));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Analytics CSV copied to clipboard.'),
            backgroundColor: AdminTheme.primaryPurple,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Widget _kv(String k, String v) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            k,
            style: const TextStyle(fontSize: 13.5, color: AdminTheme.textSecondary),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            v,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              fontFamily: 'ClashDisplay',
              color: AdminTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  // ==================== 8. CLASSES & GROUP SESSIONS ====================
  Widget _buildClassesSubPage() {
    final dateStr =
        '${_selectedClassDate.year}-${_selectedClassDate.month.toString().padLeft(2, '0')}-${_selectedClassDate.day.toString().padLeft(2, '0')}';

    return ValueListenableBuilder<List<GymClassItem>>(
      valueListenable: GymClassesService.classesNotifier,
      builder: (context, classes, _) {
        return ValueListenableBuilder<List<CoachSession>>(
          valueListenable: CoachStudioService.sessionsNotifier,
          builder: (context, sessions, _) {
            final published = classes
                .where((c) =>
                    GymClassesService.isTodayOrFutureDate(c.scheduledDate) &&
                    (c.scheduledDate == null
                        ? c.id.startsWith('cls_admin')
                        : c.scheduledDate == dateStr))
                .toList();
            final agenda = sessions
                .where((s) =>
                    s.status != 'Cancelled' &&
                    GymClassesService.isTodayOrFutureDate(s.date) &&
                    (s.date.isEmpty || s.date == dateStr))
                .toList();

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AdminSubPageAppBar(
                    title: 'Class schedule',
                    onBack: () => setState(() => _activeSection = null),
                  ),
                  AdminCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Classes & group sessions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, fontFamily: 'ClashDisplay')),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            ElevatedButton(
                              onPressed: () => CoachPostSessionDialog.show(
                                context,
                                isAdminMode: true,
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AdminTheme.primaryPurple,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.full)),
                              ),
                              child: const Text('Post session', style: TextStyle(fontFamily: 'ClashDisplay', fontWeight: FontWeight.w600)),
                            ),
                            OutlinedButton.icon(
                              onPressed: () async {
                                final now = DateTime.now();
                                final today = DateTime(now.year, now.month, now.day);
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: _selectedClassDate.isBefore(today)
                                      ? today
                                      : _selectedClassDate,
                                  firstDate: today,
                                  lastDate: DateTime(2028),
                                );
                                if (picked != null && mounted) {
                                  setState(() => _selectedClassDate = picked);
                                }
                              },
                              icon: const Icon(Icons.calendar_today_rounded, size: 14),
                              label: Text(dateStr, style: const TextStyle(fontSize: 12.5)),
                              style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11))),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  AdminCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('PUBLISHED SESSIONS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AdminTheme.textMuted, letterSpacing: 0.8)),
                        const SizedBox(height: 10),
                        if (published.isEmpty)
                          const Text('No published sessions for this date.', style: TextStyle(color: AdminTheme.textSecondary))
                        else
                          ...published.map((c) => Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                child: _kv('${c.time} · ${c.title}', c.instructor),
                              )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  AdminCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('GYM AGENDA', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AdminTheme.textMuted, letterSpacing: 0.8)),
                            InkWell(
                              onTap: () => _openInternalAppointmentModal(dateStr),
                              child: const Text('Add internal appointment', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AdminTheme.linkPurple)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ...agenda.map((s) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: _kv('${s.time} · ${s.title.isNotEmpty ? s.title : s.type}', s.instructor ?? 'Georgia Miller'),
                            )),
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
  }

  void _openInternalAppointmentModal(String dateStr) {
    final titleCtrl = TextEditingController();
    final timeCtrl = TextEditingController(text: '14:00');
    final trainers = AdminService.staffNotifier.value.map((s) => s.name).toList();
    var trainer = trainers.isNotEmpty ? trainers.first : 'Georgia Miller';

    showAdminModal(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Schedule session', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, fontFamily: 'ClashDisplay')),
            const SizedBox(height: 12),
            TextField(controller: titleCtrl, decoration: InputDecoration(labelText: 'Class or PT session', border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)))),
            const SizedBox(height: 10),
            TextField(controller: timeCtrl, decoration: InputDecoration(labelText: 'Start time', border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)))),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: trainer,
              decoration: InputDecoration(labelText: 'Trainer', border: OutlineInputBorder(borderRadius: BorderRadius.circular(11))),
              items: trainers.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
              onChanged: (v) { if (v != null) setModalState(() => trainer = v); },
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () async {
                    if (titleCtrl.text.trim().isEmpty) return;
                    await AdminService.addInternalSession(
                      title: titleCtrl.text.trim(),
                      time: timeCtrl.text.trim(),
                      trainerName: trainer,
                      dateStr: dateStr,
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AdminTheme.primaryPurple, foregroundColor: Colors.white),
                  child: const Text('Save'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 9. CHECK-IN LOG (ATTENDANCE) ====================
  Widget _buildAttendanceSubPage() {
    return ValueListenableBuilder<List<AdminCheckInRecord>>(
      valueListenable: AdminService.checkInsNotifier,
      builder: (context, checkIns, _) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AdminSubPageAppBar(
                title: 'Attendance',
                onBack: () => setState(() => _activeSection = null),
                trailing: InkWell(
                  onTap: _openRecordCheckInModal,
                  child: const Text('Record check-in', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AdminTheme.linkPurple)),
                ),
              ),
              AdminCard(
                child: Column(
                  children: checkIns.asMap().entries.map((entry) {
                    final c = entry.value;
                    final isLast = entry.key == checkIns.length - 1;
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 54,
                                child: Text(c.time, style: const TextStyle(fontWeight: FontWeight.w700, fontFamily: 'ClashDisplay')),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(c.memberName, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, fontFamily: 'ClashDisplay')),
                                    Text(c.zone, style: const TextStyle(fontSize: 12, color: AdminTheme.textSecondary)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!isLast) const Divider(color: AdminTheme.border, height: 1),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openRecordCheckInModal() {
    final members = AdminService.membersNotifier.value;
    var memberName = members.isNotEmpty ? members.first.name : 'Anu Nair';
    var zone = 'Strength floor';
    final now = TimeOfDay.now();
    final timeCtrl = TextEditingController(
      text: '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
    );

    showAdminModal(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Record check-in', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, fontFamily: 'ClashDisplay')),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: memberName,
              decoration: InputDecoration(labelText: 'Member', border: OutlineInputBorder(borderRadius: BorderRadius.circular(11))),
              items: members.map((m) => DropdownMenuItem(value: m.name, child: Text(m.name))).toList(),
              onChanged: (v) { if (v != null) setModalState(() => memberName = v); },
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: zone,
              decoration: InputDecoration(labelText: 'Gym zone', border: OutlineInputBorder(borderRadius: BorderRadius.circular(11))),
              items: const [
                DropdownMenuItem(value: 'Strength floor', child: Text('Strength floor')),
                DropdownMenuItem(value: 'Cardio zone', child: Text('Cardio zone')),
                DropdownMenuItem(value: 'Studio', child: Text('Studio')),
              ],
              onChanged: (v) { if (v != null) setModalState(() => zone = v); },
            ),
            const SizedBox(height: 10),
            TextField(controller: timeCtrl, decoration: InputDecoration(labelText: 'Check-in time', border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)))),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () async {
                    await AdminService.recordCheckIn(
                      memberName: memberName,
                      zone: zone,
                      time: timeCtrl.text.trim(),
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AdminTheme.primaryPurple, foregroundColor: Colors.white),
                  child: const Text('Save'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInbodySyncSubPage() {
    return ValueListenableBuilder<List<Map<String, dynamic>>>(
      valueListenable: InbodyService.unmatchedScansNotifier,
      builder: (context, unmatched, _) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => setState(() => _activeSection = null),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                  ),
                  const Text(
                    'InBody Machine Sync',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'ClashDisplay',
                      color: AdminTheme.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 1. USB CSV Bulk Import
              AdminCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'STANDALONE MACHINE (USB CSV IMPORT)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AdminTheme.textMuted,
                        letterSpacing: 0.7,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Export CSV from the InBody machine onto a USB drive, then paste the CSV rows below to match members by phone/name.',
                      style: TextStyle(fontSize: 12, color: AdminTheme.textMuted),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _showCsvImportDialog,
                        icon: const Icon(Icons.upload_file_rounded, size: 18),
                        label: const Text('Import InBody CSV'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AdminTheme.primaryPurple,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 2. Lookin'Body Web Webhook
              AdminCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "LOOKIN'BODY WEB WEBHOOK (OPTIONAL)",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AdminTheme.textMuted,
                        letterSpacing: 0.7,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'When Lookin\'Body Web is enabled, point its webhook to your Supabase Edge Function:',
                      style: TextStyle(fontSize: 12, color: AdminTheme.textMuted),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              '/functions/v1/inbody-ingest',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              Clipboard.setData(
                                const ClipboardData(
                                  text: '/functions/v1/inbody-ingest',
                                ),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Endpoint path copied'),
                                ),
                              );
                            },
                            icon: const Icon(Icons.copy_rounded, size: 16),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 3. Unmatched Scans Inbox
              AdminCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'UNMATCHED SCANS (${unmatched.length})',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AdminTheme.textMuted,
                        letterSpacing: 0.7,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (unmatched.isEmpty)
                      const Text(
                        'All imported machine scans are matched to members.',
                        style: TextStyle(fontSize: 12, color: AdminTheme.textMuted),
                      )
                    else
                      ...unmatched.map((scan) {
                        final scanId = scan['id']?.toString() ?? '';
                        final mId = scan['machine_member_id']?.toString() ?? '';
                        final wt = scan['weight'] ?? 0;
                        final bf = scan['body_fat_percent'] ?? 0;
                        final smm = scan['muscle_mass'] ?? 0;
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            '${scan['member_name'] ?? 'Guest'} (${mId.isEmpty ? 'No ID' : mId})',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            '$wt kg · $bf% BF · $smm kg SMM',
                            style: const TextStyle(fontSize: 11),
                          ),
                          trailing: TextButton(
                            onPressed: () => _showAssignScanDialog(scanId),
                            child: const Text('Assign'),
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showCsvImportDialog() async {
    final ctrl = TextEditingController();
    final csv = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Paste InBody USB CSV'),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: 'ID,Name,Weight,PBF,SMM,TBW\n9876543210,Anagh Sanil,76.2,19.4,34.8,42.1',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: const Text('Import'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (csv == null || csv.trim().isEmpty || !mounted) return;
    final res = await InbodyService.importCsvForGym(csv);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Imported: ${res.matched} matched, ${res.unmatched} unmatched',
        ),
      ),
    );
  }

  Future<void> _showAssignScanDialog(String scanId) async {
    final members = CoachStudioService.membersNotifier.value;
    final picked = await showDialog<CoachMember>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Assign Scan to Member'),
        children: members
            .map(
              (m) => SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, m),
                child: Text(m.name),
              ),
            )
            .toList(),
      ),
    );
    if (picked == null) return;
    await InbodyService.assignUnmatchedScan(scanId, picked);
  }
}
