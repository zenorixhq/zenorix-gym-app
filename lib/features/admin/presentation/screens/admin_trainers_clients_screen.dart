import 'package:fitnessapp/core/constants/gym_branches.dart';
import 'package:fitnessapp/features/admin/models/admin_models.dart';
import 'package:fitnessapp/features/admin/presentation/widgets/admin_ui_components.dart';
import 'package:fitnessapp/features/admin/services/admin_service.dart';
import 'package:fitnessapp/shared/widgets/native_tab_transition.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AdminTrainersClientsScreen extends StatefulWidget {
  const AdminTrainersClientsScreen({super.key});

  @override
  State<AdminTrainersClientsScreen> createState() =>
      _AdminTrainersClientsScreenState();
}

class _AdminTrainersClientsScreenState
    extends State<AdminTrainersClientsScreen> {
  String _selectedBranch = 'Vyttila'; // 'Vyttila' or 'M.G. Road'
  int _subTab = 0; // 0: Clients, 1: Trainers

  void _openAssignTrainerSheet(AdminMemberRecord member) {
    final branch = GymBranches.shortName(member.gymBranch);
    final allTrainers = AdminService.staffNotifier.value
        .where((s) => s.role == 'Trainer')
        .toList();
    final sameBranch = allTrainers
        .where((s) => GymBranches.shortName(s.gymBranch) == branch)
        .map((s) => s.name)
        .toList();
    final otherBranch = allTrainers
        .where((s) => GymBranches.shortName(s.gymBranch) != branch)
        .map((s) => s.name)
        .toList();
    final branchTrainers = [...sameBranch, ...otherBranch];

    String selectedTrainer = branchTrainers.contains(member.assignedTrainer)
        ? member.assignedTrainer
        : 'Unassigned';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final options = [...branchTrainers, 'Unassigned'];
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Assign trainer',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'ClashDisplay',
                    color: AdminTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: AdminTheme.lavenderBg,
                        child: Text(
                          member.initials,
                          style: const TextStyle(
                            fontFamily: 'ClashDisplay',
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: AdminTheme.lavenderInk,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              member.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'ClashDisplay',
                                color: AdminTheme.textPrimary,
                              ),
                            ),
                            Text(
                              '$branch branch',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AdminTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Trainers at $branch',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AdminTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                ...options.map((opt) {
                  final isSelected = selectedTrainer == opt;
                  return InkWell(
                    onTap: () => setSheetState(() => selectedTrainer = opt),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: AdminTheme.border),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isSelected
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            color: isSelected
                                ? const Color(0xFF683AD1)
                                : const Color(0xFF94A3B8),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            opt,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: AdminTheme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      await AdminService.assignMemberTrainer(
                        memberId: member.id,
                        trainerName: selectedTrainer,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Assigned ${member.name} to $selectedTrainer ($branch)',
                            ),
                            backgroundColor: AdminTheme.primaryPurple,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF683AD1),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Save assignment',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'ClashDisplay',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openTrainerClientsSheet(AdminStaffMember trainer) {
    final branch = GymBranches.shortName(trainer.gymBranch);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => ValueListenableBuilder<List<AdminMemberRecord>>(
        valueListenable: AdminService.membersNotifier,
        builder: (context, members, _) {
          final branchMembers = members
              .where((m) => GymBranches.shortName(m.gymBranch) == branch)
              .toList();
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '${trainer.name} · $branch',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'ClashDisplay',
                    color: AdminTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Assign clients in $branch branch only',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AdminTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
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
                        leading: CircleAvatar(
                          backgroundColor: AdminTheme.lavenderBg,
                          child: Text(
                            m.initials,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AdminTheme.lavenderInk,
                            ),
                          ),
                        ),
                        title: Text(
                          m.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'ClashDisplay',
                          ),
                        ),
                        subtitle: Text(
                          isAssigned
                              ? 'Assigned'
                              : 'Current: ${m.assignedTrainer}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isAssigned
                                ? const Color(0xFF683AD1)
                                : AdminTheme.textSecondary,
                          ),
                        ),
                        trailing: TextButton(
                          onPressed: () async {
                            await AdminService.assignMemberTrainer(
                              memberId: m.id,
                              trainerName:
                                  isAssigned ? 'Unassigned' : trainer.name,
                            );
                          },
                          child: Text(
                            isAssigned ? 'Unassign' : 'Assign',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: isAssigned
                                  ? const Color(0xFFDC2626)
                                  : AdminTheme.linkPurple,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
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
          'Trainers & clients',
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
            child: Padding(
              padding: const EdgeInsets.fromLTRB(19, 8, 19, 24),
              child: Column(
                children: [
                  // 1. Branch Selector Pills (Vyttila | M.G. Road)
                  Row(
                    children: ['Vyttila', 'M.G. Road'].map((branch) {
                      final isSelected = _selectedBranch == branch;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: branch == 'Vyttila' ? 8 : 0,
                            left: branch == 'M.G. Road' ? 8 : 0,
                          ),
                          child: InkWell(
                            onTap: () =>
                                setState(() => _selectedBranch = branch),
                            borderRadius: BorderRadius.circular(24),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFFEDE9FE)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF683AD1)
                                      : const Color(0xFFD6D1DD),
                                  width: isSelected ? 1.5 : 1,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                branch,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'ClashDisplay',
                                  color: isSelected
                                      ? const Color(0xFF683AD1)
                                      : AdminTheme.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 12),

                  // 2. Sub-tab Switcher (Clients | Trainers)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEBE8F0),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        _subTabButton(0, 'Clients'),
                        _subTabButton(1, 'Trainers'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 3. List Card
                  Expanded(
                    child: NativeTabSwitcher(
                      tabIndex: _subTab,
                      child: _subTab == 0
                          ? ValueListenableBuilder<List<AdminMemberRecord>>(
                            valueListenable: AdminService.membersNotifier,
                            builder: (context, members, _) {
                              final filtered = members
                                  .where((m) =>
                                      GymBranches.shortName(m.gymBranch) ==
                                      _selectedBranch)
                                  .toList();
                              if (filtered.isEmpty) {
                                return Center(
                                  child: Text(
                                    'No clients in $_selectedBranch branch.',
                                    style: const TextStyle(
                                      color: AdminTheme.textSecondary,
                                    ),
                                  ),
                                );
                              }
                              return AdminCard(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                child: ListView.separated(
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, _) => const Divider(
                                    color: AdminTheme.border,
                                    height: 1,
                                  ),
                                  itemBuilder: (_, idx) {
                                    final m = filtered[idx];
                                    return ListTile(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        vertical: 4,
                                      ),
                                      onTap: () => _openAssignTrainerSheet(m),
                                      leading: CircleAvatar(
                                        radius: 20,
                                        backgroundColor: AdminTheme.lavenderBg,
                                        child: Text(
                                          m.initials,
                                          style: const TextStyle(
                                            fontFamily: 'ClashDisplay',
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                            color: AdminTheme.lavenderInk,
                                          ),
                                        ),
                                      ),
                                      title: Text(
                                        m.name,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          fontFamily: 'ClashDisplay',
                                          color: AdminTheme.textPrimary,
                                        ),
                                      ),
                                      subtitle: Text(
                                        'Coach: ${m.assignedTrainer}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AdminTheme.textSecondary,
                                        ),
                                      ),
                                      trailing: const Icon(
                                        Icons.chevron_right_rounded,
                                        color: AdminTheme.textMuted,
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          )
                        : ValueListenableBuilder<List<AdminStaffMember>>(
                            valueListenable: AdminService.staffNotifier,
                            builder: (context, staff, _) {
                              final filtered = staff
                                  .where((s) =>
                                      s.role == 'Trainer' &&
                                      GymBranches.shortName(s.gymBranch) ==
                                          _selectedBranch)
                                  .toList();
                              if (filtered.isEmpty) {
                                return Center(
                                  child: Text(
                                    'No trainers in $_selectedBranch branch.',
                                    style: const TextStyle(
                                      color: AdminTheme.textSecondary,
                                    ),
                                  ),
                                );
                              }
                              return AdminCard(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                child: ListView.separated(
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, _) => const Divider(
                                    color: AdminTheme.border,
                                    height: 1,
                                  ),
                                  itemBuilder: (_, idx) {
                                    final t = filtered[idx];
                                    final initials = t.name
                                        .trim()
                                        .split(RegExp(r'\s+'))
                                        .where((p) => p.isNotEmpty)
                                        .take(2)
                                        .map((p) => p[0].toUpperCase())
                                        .join();
                                    return ListTile(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        vertical: 4,
                                      ),
                                      onTap: () => _openTrainerClientsSheet(t),
                                      leading: CircleAvatar(
                                        radius: 20,
                                        backgroundColor: AdminTheme.lavenderBg,
                                        child: Text(
                                          initials,
                                          style: const TextStyle(
                                            fontFamily: 'ClashDisplay',
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                            color: AdminTheme.lavenderInk,
                                          ),
                                        ),
                                      ),
                                      title: Text(
                                        t.name,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          fontFamily: 'ClashDisplay',
                                          color: AdminTheme.textPrimary,
                                        ),
                                      ),
                                      subtitle: Text(
                                        '${t.assignedMembers} assigned clients · ${t.sessionsDelivered} sessions',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AdminTheme.textSecondary,
                                        ),
                                      ),
                                      trailing: const Icon(
                                        Icons.chevron_right_rounded,
                                        color: AdminTheme.textMuted,
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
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

  Widget _subTabButton(int index, String label) {
    final isSelected = _subTab == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _subTab = index),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFEDE9FE) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              fontFamily: 'ClashDisplay',
              color: isSelected
                  ? const Color(0xFF683AD1)
                  : AdminTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
