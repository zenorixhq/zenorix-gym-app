import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/core/constants/gym_branches.dart';
import 'package:fitnessapp/features/admin/models/admin_models.dart';
import 'package:fitnessapp/features/admin/presentation/widgets/add_edit_member_sheet.dart';
import 'package:fitnessapp/features/admin/presentation/widgets/admin_ui_components.dart';
import 'package:fitnessapp/features/admin/presentation/widgets/member_csv_import_dialog.dart';
import 'package:fitnessapp/features/admin/services/admin_service.dart';
import 'package:fitnessapp/features/admin/services/member_sheet_csv_service.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:fitnessapp/features/profile/services/user_profile_service.dart';
import 'package:fitnessapp/shared/widgets/native_tab_transition.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AdminMembersTab extends StatefulWidget {
  final String initialFilter;
  final ValueChanged<bool>? onSubPageChanged;

  const AdminMembersTab({
    super.key,
    this.initialFilter = 'All',
    this.onSubPageChanged,
  });

  @override
  State<AdminMembersTab> createState() => _AdminMembersTabState();
}

class _AdminMembersTabState extends State<AdminMembersTab> {
  final TextEditingController _searchCtrl = TextEditingController();
  late String _statusFilter;
  String _branchFilter = 'All Branches';
  String _trainerFilter = 'All Trainers';
  String _executiveFilter = 'All Execs';
  String? _selectedMemberId;
  bool _lastReportedSubPage = false;
  bool _isRenewing = false;

  String _renewPlan = 'Monthly';
  String _renewPaymentStatus = 'Received';

  IconData _planIcon(String plan) {
    final lower = plan.toLowerCase();
    if (lower.contains('elite') || lower.contains('annual')) {
      return Icons.workspace_premium_rounded;
    }
    if (lower.contains('pro')) {
      return Icons.bolt_rounded;
    }
    if (lower.contains('pt')) {
      return Icons.fitness_center_rounded;
    }
    return Icons.verified_user_rounded;
  }

  Color _planIconColor(String plan) {
    final lower = plan.toLowerCase();
    if (lower.contains('elite') || lower.contains('annual')) {
      return const Color(0xFFD4AF37);
    }
    if (lower.contains('pro')) {
      return AdminTheme.primaryPurple;
    }
    return const Color(0xFF0D9488);
  }

  @override
  void initState() {
    super.initState();
    _statusFilter = widget.initialFilter;
    if (AdminService.lastSyncStatusNotifier.value == null) {
      AdminService.syncFromSupabase();
    }
  }

  @override
  void didUpdateWidget(AdminMembersTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialFilter != oldWidget.initialFilter) {
      setState(() {
        _statusFilter = widget.initialFilter;
        _selectedMemberId = null;
        _isRenewing = false;
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String _shortStatusLabel(String status) {
    if (status == 'Expiring soon') return 'Due soon';
    if (status == 'Pending start') return 'Pending';
    return status;
  }

  Color _statusTextColor(String status) {
    if (status == 'Expired') return const Color(0xFFDC2626);
    if (status == 'Expiring soon') return const Color(0xFFB45309);
    if (status == 'Pending start') return const Color(0xFF4F46E5);
    if (status == 'Frozen') return const Color(0xFF0284C7);
    return const Color(0xFF15803D);
  }

  Future<void> _exportCsv(List<AdminMemberRecord> members) async {
    final csv = MemberSheetCsvService.generateCsv(members);
    await Clipboard.setData(ClipboardData(text: csv));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Copied ${members.length} members as 10-column CSV to clipboard.',
        ),
      ),
    );
  }

  Future<void> _showFreezeDialog(AdminMemberRecord member) async {
    final daysCtrl = TextEditingController(text: '14');
    final days = await showDialog<int>(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        title: Text('Freeze ${member.name}'),
        content: TextField(
          controller: daysCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Days to freeze',
            hintText: 'e.g. 19',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dlgCtx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminTheme.primaryPurple,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              final d = int.tryParse(daysCtrl.text.trim()) ?? 0;
              if (d <= 0) return;
              Navigator.of(dlgCtx).pop(d);
            },
            child: const Text('Freeze & Extend DOE'),
          ),
        ],
      ),
    );
    daysCtrl.dispose();
    if (days != null && days > 0) {
      await AdminService.freezeMembership(member.id, days);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Frozen for $days days (DOE extended).'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubPage = _selectedMemberId != null;
    if (isSubPage != _lastReportedSubPage) {
      _lastReportedSubPage = isSubPage;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onSubPageChanged?.call(isSubPage);
      });
    }
    return ValueListenableBuilder<List<AdminMemberRecord>>(
      valueListenable: AdminService.membersNotifier,
      builder: (context, members, _) {
        final String viewKey;
        final Widget viewWidget;
        if (_selectedMemberId != null) {
          final member = members.firstWhere(
            (m) => m.id == _selectedMemberId,
            orElse: () => members.first,
          );
          if (_isRenewing) {
            viewKey = 'renew_${member.id}';
            viewWidget = _buildRenewView(member);
          } else {
            viewKey = 'profile_${member.id}';
            viewWidget = _buildMemberProfileView(member);
          }
        } else {
          viewKey = 'list';
          viewWidget = _buildDirectoryView(members);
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
            key: ValueKey<String>(viewKey),
            child: viewWidget,
          ),
        );
      },
    );
  }

  Widget _buildDirectoryView(List<AdminMemberRecord> members) {
        final trainers = <String>{
          'All Trainers',
          ...members
              .map((m) => m.assignedTrainer.trim())
              .where((t) => t.isNotEmpty),
        }.toList()
          ..sort((a, b) => a == 'All Trainers'
              ? -1
              : (b == 'All Trainers' ? 1 : a.compareTo(b)));
        final executives = <String>{
          'All Execs',
          ...members
              .map((m) => m.executiveName.trim())
              .where((e) => e.isNotEmpty),
        }.toList()
          ..sort((a, b) => a == 'All Execs'
              ? -1
              : (b == 'All Execs' ? 1 : a.compareTo(b)));

        final effectiveTrainerFilter =
            trainers.contains(_trainerFilter) ? _trainerFilter : 'All Trainers';
        final effectiveExecFilter =
            executives.contains(_executiveFilter) ? _executiveFilter : 'All Execs';

        final query = _searchCtrl.text.trim().toLowerCase();
        final filtered = members.where((m) {
          final status = m.computedStatus;
          if (_statusFilter == 'PT Only') {
            if (!m.hasPt) return false;
          } else if (_statusFilter != 'All' && status != _statusFilter) {
            return false;
          }
          if (_branchFilter != 'All Branches') {
            final short = GymBranches.shortName(m.gymBranch);
            if (short != _branchFilter) return false;
          }
          if (effectiveTrainerFilter != 'All Trainers' &&
              m.assignedTrainer.trim() != effectiveTrainerFilter) {
            return false;
          }
          if (effectiveExecFilter != 'All Execs' &&
              m.executiveName.trim() != effectiveExecFilter) {
            return false;
          }
          if (query.isNotEmpty &&
              !m.name.toLowerCase().contains(query) &&
              !m.plan.toLowerCase().contains(query) &&
              !m.phone.toLowerCase().contains(query) &&
              !m.email.toLowerCase().contains(query) &&
              !m.assignedTrainer.toLowerCase().contains(query) &&
              !m.executiveName.toLowerCase().contains(query) &&
              !m.gymBranch.toLowerCase().contains(query)) {
            return false;
          }
          return true;
        }).toList();

        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Members',
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'ClashDisplay',
                        color: AdminTheme.textPrimary,
                        letterSpacing: -0.7,
                      ),
                    ),
                  ),
                  ValueListenableBuilder<bool>(
                    valueListenable: AdminService.isSyncingNotifier,
                    builder: (context, syncing, _) {
                      return IconButton(
                        tooltip: 'Sync from Cloud',
                        onPressed: syncing ? null : AdminService.syncFromSupabase,
                        icon: syncing
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.sync_rounded, size: 21),
                        color: AdminTheme.textPrimary,
                      );
                    },
                  ),
                  IconButton(
                    tooltip: 'Import CSV Sheet',
                    onPressed: () async {
                      final count = await MemberCsvImportDialog.show(context);
                      if (count != null && count > 0 && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Imported $count members.')),
                        );
                      }
                    },
                    icon: const Icon(Icons.upload_file_rounded, size: 21),
                    color: AdminTheme.textPrimary,
                  ),
                  IconButton(
                    tooltip: 'Export CSV Backup',
                    onPressed: () => _exportCsv(filtered),
                    icon: const Icon(Icons.download_rounded, size: 21),
                    color: AdminTheme.textPrimary,
                  ),
                  ElevatedButton.icon(
                    onPressed: () => AddEditMemberSheet.show(context),
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: const Text('Add'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminTheme.primaryPurple,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Search & Filter
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: const Color(0xFFD6D1DD)),
                      ),
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(fontSize: 14),
                        decoration: const InputDecoration(
                          hintText: 'Search name, phone, package, trainer...',
                          hintStyle: TextStyle(color: Color(0xFF94A3B8)),
                          prefixIcon: Icon(Icons.search_rounded, size: 18),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: const Color(0xFFD6D1DD)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: const {
                            'All',
                            'Active',
                            'Pending start',
                            'Expiring soon',
                            'Expired',
                            'Frozen',
                            'PT Only',
                          }.contains(_statusFilter)
                              ? _statusFilter
                              : 'All',
                          isExpanded: true,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AdminTheme.textPrimary,
                            fontFamily: 'Satoshi',
                            fontWeight: FontWeight.w600,
                          ),
                          items: const [
                            DropdownMenuItem(value: 'All', child: Text('All')),
                            DropdownMenuItem(value: 'Active', child: Text('Active')),
                            DropdownMenuItem(
                              value: 'Pending start',
                              child: Text('Pending start'),
                            ),
                            DropdownMenuItem(
                              value: 'Expiring soon',
                              child: Text('Expiring soon'),
                            ),
                            DropdownMenuItem(value: 'Expired', child: Text('Expired')),
                            DropdownMenuItem(value: 'Frozen', child: Text('Frozen')),
                            DropdownMenuItem(value: 'PT Only', child: Text('PT Only')),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _statusFilter = v);
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              if (trainers.length > 1 || executives.length > 1) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (trainers.length > 1)
                      Expanded(
                        child: Container(
                          height: 38,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: effectiveTrainerFilter,
                              isExpanded: true,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AdminTheme.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                              items: trainers
                                  .map((t) => DropdownMenuItem(
                                        value: t,
                                        child: Text(t, overflow: TextOverflow.ellipsis),
                                      ))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _trainerFilter = v);
                              },
                            ),
                          ),
                        ),
                      ),
                    if (trainers.length > 1 && executives.length > 1)
                      const SizedBox(width: 8),
                    if (executives.length > 1)
                      Expanded(
                        child: Container(
                          height: 38,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: effectiveExecFilter,
                              isExpanded: true,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AdminTheme.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                              items: executives
                                  .map((e) => DropdownMenuItem(
                                        value: e,
                                        child: Text(e, overflow: TextOverflow.ellipsis),
                                      ))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _executiveFilter = v);
                              },
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],

              const SizedBox(height: 10),

              // Branch Filter Pills (Vyttila / M.G. Road)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    'All Branches',
                    'Vyttila',
                    'M.G. Road',
                  ].map((branch) {
                    final isSelected = _branchFilter == branch;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        onTap: () => setState(() => _branchFilter = branch),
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

              const SizedBox(height: 12),

              ValueListenableBuilder<String?>(
                valueListenable: AdminService.lastSyncStatusNotifier,
                builder: (context, syncMsg, _) {
                  final isError = syncMsg != null &&
                      (syncMsg.contains('blocked') || syncMsg.contains('error'));
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            syncMsg != null
                                ? 'Showing ${filtered.length} of ${members.length} • $syncMsg'
                                : 'Showing ${filtered.length} of ${members.length} members',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: isError
                                  ? const Color(0xFFDC2626)
                                  : AdminTheme.textSecondary,
                            ),
                          ),
                        ),
                        if (isError)
                          TextButton(
                            onPressed: AdminService.syncFromSupabase,
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              minimumSize: const Size(0, 24),
                            ),
                            child: const Text(
                              'Retry',
                              style: TextStyle(fontSize: 11.5),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),

              AdminCard(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                child: filtered.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 28),
                        child: Center(
                          child: Text(
                            'No matching members.',
                            style: TextStyle(color: AdminTheme.textSecondary),
                          ),
                        ),
                      )
                    : Column(
                        children: filtered.asMap().entries.map((entry) {
                          final m = entry.value;
                          final isLast = entry.key == filtered.length - 1;
                          return Column(
                            children: [
                              InkWell(
                                onTap: () {
                                  setState(() {
                                    _selectedMemberId = m.id;
                                    _renewPlan = m.plan;
                                    _isRenewing = false;
                                  });
                                },
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              m.name,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                                fontFamily: 'ClashDisplay',
                                                color: AdminTheme.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Row(
                                              children: [
                                                Icon(
                                                  _planIcon(m.plan),
                                                  size: 13.5,
                                                  color: _planIconColor(m.plan),
                                                ),
                                                const SizedBox(width: 4),
                                                Flexible(
                                                  child: Text(
                                                    '${m.plan} · ${m.expiryDate}',
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 12.5,
                                                      color: AdminTheme.textSecondary,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                          horizontal: 6,
                                                          vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        const Color(0xFFF1F5F9),
                                                    borderRadius:
                                                        BorderRadius.circular(6),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Icon(
                                                        Icons.location_on_rounded,
                                                        size: 11,
                                                        color: m.gymBranch
                                                                .toLowerCase()
                                                                .contains('m.g')
                                                            ? const Color(
                                                                0xFFD4B151)
                                                            : const Color(
                                                                0xFF683AD1),
                                                      ),
                                                      const SizedBox(width: 3),
                                                      Text(
                                                        GymBranches.shortName(
                                                            m.gymBranch),
                                                        style: const TextStyle(
                                                          fontSize: 10.5,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color:
                                                              Color(0xFF475569),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                        Text(
                                          _shortStatusLabel(m.computedStatus),
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            fontFamily: 'ClashDisplay',
                                            color: _statusTextColor(m.computedStatus),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              if (!isLast)
                                const Divider(color: AdminTheme.border, height: 1),
                            ],
                          );
                        }).toList(),
                      ),
              ),
            ],
          ),
        );
  }

  Widget _buildMemberProfileView(AdminMemberRecord member) {
    final memberBranch = GymBranches.shortName(member.gymBranch);
    final staffList = AdminService.staffNotifier.value
        .where((s) =>
            s.role == 'Trainer' &&
            GymBranches.shortName(s.gymBranch) == memberBranch)
        .map((s) => s.name)
        .toList();

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminSubPageAppBar(
            title: 'Member profile',
            onBack: () => setState(() => _selectedMemberId = null),
          ),

          // Identity card
          AdminCard(
            padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 18),
            child: Column(
              children: [
                ClipOval(
                  child: Builder(
                    builder: (context) {
                      final isCurrent = member.name.trim().toLowerCase() ==
                          UserProfileService.currentProfile.fullName
                              .trim()
                              .toLowerCase();
                      final avatar = isCurrent
                          ? ProfileImageService.avatarNotifier.value
                          : '';
                      return ProfileImageService.buildAvatarWidget(
                        avatar,
                        size: 68,
                        fallback: Container(
                          width: 68,
                          height: 68,
                          decoration: const BoxDecoration(
                            color: AdminTheme.lavenderBg,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            member.initials,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'ClashDisplay',
                              color: AdminTheme.lavenderInk,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  member.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'ClashDisplay',
                    color: AdminTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${member.gymBranch} · ${member.phone}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AdminTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Unit 45 Sheet Enrollment Actions & Metadata
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      AddEditMemberSheet.show(context, existing: member),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Edit Enrollment'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showFreezeDialog(member),
                  icon: const Icon(Icons.ac_unit_rounded, size: 16),
                  label: Text(
                    member.freezeDays > 0
                        ? 'Freeze (${member.freezeDays}d)'
                        : 'Freeze Days',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AdminTheme.border),
            ),
            child: Wrap(
              spacing: 14,
              runSpacing: 8,
              children: [
                _metaChip(
                  'DOA',
                  member.admissionDate != null
                      ? MemberSheetCsvService.formatSheetDate(member.admissionDate)
                      : '—',
                ),
                _metaChip(
                  'DOJ',
                  member.joiningDate != null
                      ? MemberSheetCsvService.formatSheetDate(member.joiningDate)
                      : 'Pending start',
                ),
                _metaChip(
                  'DOE',
                  member.expiryDateValue != null
                      ? MemberSheetCsvService.formatSheetDate(member.expiryDateValue)
                      : member.expiryDate,
                ),
                _metaChip(
                  'Trainer (PT)',
                  member.assignedTrainer.isEmpty ? 'None' : member.assignedTrainer,
                ),
                _metaChip(
                  'Executive',
                  member.executiveName.isEmpty ? '—' : member.executiveName,
                ),
                _metaChip(
                  'Email',
                  member.email.isEmpty ? '—' : member.email,
                ),
                _metaChip(
                  'App Account',
                  member.isLinkedToAccount ? 'Linked' : 'Not signed up',
                ),
                if (member.freezeDays > 0)
                  _metaChip('Freezing', '${member.freezeDays} DAYS'),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Purple Membership Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AdminTheme.purpleHeroGradient,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Icon(
                              _planIcon(member.plan),
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Flexible(
                            child: Text(
                              '${member.plan} membership',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'ClashDisplay',
                                color: Colors.white,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(AppRadii.full),
                      ),
                      child: Text(
                        member.status.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Expiry · ${member.expiryDate}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFFEEE1FC),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _renewPlan = member.plan;
                      _isRenewing = true;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AdminTheme.primaryPurple,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.full),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                  ),
                  child: const Text(
                    'Renew membership',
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

          // Assigned trainer card
          AdminCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Assigned trainer (${GymBranches.shortName(member.gymBranch)} only)',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AdminTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                if (staffList.isEmpty)
                  Text(
                    'No trainers available in ${GymBranches.shortName(member.gymBranch)}.',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AdminTheme.textMuted,
                    ),
                  )
                else
                  Container(
                    height: 46,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: const Color(0xFFD8D3DF)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: member.assignedTrainer.isEmpty
                            ? ''
                            : (staffList.contains(member.assignedTrainer)
                                ? member.assignedTrainer
                                : null),
                        hint: Text(
                          'Select ${GymBranches.shortName(member.gymBranch)} trainer',
                          style: const TextStyle(fontSize: 13),
                        ),
                        isExpanded: true,
                        items: [
                          const DropdownMenuItem(
                            value: '',
                            child: Text('Unassigned'),
                          ),
                          ...staffList.map(
                            (t) => DropdownMenuItem(
                              value: t,
                              child: Text(t),
                            ),
                          ),
                        ],
                        onChanged: (val) async {
                          if (val != null) {
                            await AdminService.assignMemberTrainer(
                              memberId: member.id,
                              trainerName: val,
                            );
                          }
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRenewView(AdminMemberRecord member) {
    final amount = AdminService.planPrices[_renewPlan] ?? 2500;
    final newExpiry = AdminService.computeNextExpiry(member.expiryDate, _renewPlan);

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminSubPageAppBar(
            title: 'Renew membership',
            onBack: () => setState(() => _isRenewing = false),
          ),
          AdminCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.name,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'ClashDisplay',
                    color: AdminTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Membership plan',
                  style: TextStyle(fontSize: 12.5, color: AdminTheme.textSecondary),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: const Color(0xFFD8D3DF)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _renewPlan,
                      isExpanded: true,
                      items: const [
                        DropdownMenuItem(value: 'Monthly', child: Text('Monthly')),
                        DropdownMenuItem(value: 'Quarterly', child: Text('Quarterly')),
                        DropdownMenuItem(value: 'Annual', child: Text('Annual')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _renewPlan = v);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Payment status',
                  style: TextStyle(fontSize: 12.5, color: AdminTheme.textSecondary),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: const Color(0xFFD8D3DF)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _renewPaymentStatus,
                      isExpanded: true,
                      items: const [
                        DropdownMenuItem(value: 'Received', child: Text('Received')),
                        DropdownMenuItem(value: 'Pending', child: Text('Pending')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _renewPaymentStatus = v);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _summaryRow('Amount', AdminService.formatCurrency(amount)),
                const Divider(color: AdminTheme.border, height: 18),
                _summaryRow('Current expiry', member.expiryDate),
                const Divider(color: AdminTheme.border, height: 18),
                _summaryRow('New expiry', newExpiry),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      await AdminService.renewMember(
                        memberId: member.id,
                        plan: _renewPlan,
                        paymentStatus: _renewPaymentStatus,
                      );
                      if (mounted) {
                        setState(() => _isRenewing = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${member.name} renewed on $_renewPlan plan!',
                            ),
                            backgroundColor: const Color(0xFF10B981),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminTheme.primaryPurple,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.full),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      'Confirm renewal',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'ClashDisplay',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13.5, color: AdminTheme.textSecondary),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontFamily: 'ClashDisplay',
            color: AdminTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _metaChip(String label, String value) {
    return SizedBox(
      width: 140,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: AdminTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AdminTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
