import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_add_upcoming_dialog.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_alerts_dialog.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_assign_program_dialog.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_earnings_dialog.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_member_profile_view.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_plan_dialog.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_profile_modal.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_session_dialog.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/workout/services/workout_library_service.dart';
import 'package:flutter/material.dart';

class CoachStudioScreen extends StatefulWidget {
  final int initialTab;

  const CoachStudioScreen({super.key, this.initialTab = 0});

  @override
  State<CoachStudioScreen> createState() => _CoachStudioScreenState();
}

class _CoachStudioScreenState extends State<CoachStudioScreen> {
  late int _currentTab; // 0: Home, 1: Schedule, 2: Members, 3: Plans
  int? _activeMemberId; // When non-null, shows full member profile

  // Schedule Tab state
  int _selectedDayIndex = 0; // 0 to 6
  String _sessionFilter = 'All'; // 'All', '1-on-1 PT', 'Group class'
  final List<String> _weekDays = ['Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu'];

  // Members Tab state
  String _memberSearchQuery = '';
  String _memberSegmentFilter = 'All'; // 'All', '1-on-1 PT', 'Fat Loss', 'Hypertrophy', 'At-Risk'

  // Plans Tab state
  String _planCategoryFilter = 'All'; // 'All', 'Strength', 'Mobility', 'Conditioning'

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initialTab;
    CoachStudioService.initialize();
  }

  void _switchTab(int index) {
    setState(() {
      _currentTab = index;
      _activeMemberId = null;
    });
  }

  Color _getAvatarBg(int id) {
    if (id == 0) return const Color(0xFFE9E2FA);
    if (id == 1) return const Color(0xFFE1EEEA);
    return const Color(0xFFF7E5D8);
  }

  Color _getAvatarFg(int id) {
    if (id == 0) return const Color(0xFF654799);
    if (id == 1) return const Color(0xFF36665B);
    return const Color(0xFF955C38);
  }

  @override
  Widget build(BuildContext context) {
    final coachName = AuthService.displayName.isNotEmpty && AuthService.displayName != 'Member'
        ? AuthService.displayName
        : 'Coach Georgia Miller';

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: AppSpacing.lg,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/unit45_emblem_dark.png',
              height: 34,
              width: 34,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF8440DF).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFF8440DF), width: 1),
              ),
              child: const Text(
                'COACH STUDIO',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: Color(0xFF8440DF),
                ),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.lg),
            child: InkWell(
              onTap: () => CoachProfileModal.show(context, onSelectTab: _switchTab),
              borderRadius: BorderRadius.circular(AppRadii.full),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFECE5FF),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF8440DF), width: 1.5),
                ),
                child: const Center(
                  child: Text(
                    'GM',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF6941AF),
                      fontFamily: 'ClashDisplay',
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Content
          Positioned.fill(
            child: _activeMemberId != null
                ? CoachMemberProfileView(
                    memberId: _activeMemberId!,
                    onBack: () => setState(() => _activeMemberId = null),
                  )
                : _buildTabContent(coachName),
          ),

          // Floating Bottom Navigation Dock
          Positioned(
            left: 16,
            right: 16,
            bottom: 20,
            child: SafeArea(
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 480),
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF54420F), Color(0xFF251815), Color(0xFF39220B)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFD4B151), width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFDAB72E).withValues(alpha: 0.25),
                        blurRadius: 18,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      _buildDockItem(0, 'Home', Icons.dashboard_rounded),
                      _buildDockItem(1, 'Schedule', Icons.calendar_month_rounded),
                      _buildDockItem(2, 'Members', Icons.groups_rounded),
                      _buildDockItem(3, 'Plans', Icons.fitness_center_rounded),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDockItem(int index, String label, IconData icon) {
    final isSelected = _currentTab == index && _activeMemberId == null;

    return Expanded(
      child: GestureDetector(
        onTap: () => _switchTab(index),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white.withValues(alpha: 0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 19,
                color: isSelected ? Colors.white : const Color(0xFFDFD6C8),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? Colors.white : const Color(0xFFDFD6C8),
                  fontFamily: 'ClashDisplay',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(String coachName) {
    switch (_currentTab) {
      case 0:
        return _buildHomeTab(coachName);
      case 1:
        return _buildScheduleTab();
      case 2:
        return _buildMembersTab();
      case 3:
        return _buildPlansTab();
      default:
        return _buildHomeTab(coachName);
    }
  }

  // ==========================================
  // TAB 0: HOME VIEW
  // ==========================================
  Widget _buildHomeTab(String coachName) {
    return ValueListenableBuilder<List<CoachSession>>(
      valueListenable: CoachStudioService.sessionsNotifier,
      builder: (context, sessions, _) {
        final completedCount = sessions.where((s) => s.isCompleted).length;
        final nextIndex = sessions.indexWhere((s) => !s.isCompleted);
        final members = CoachStudioService.membersNotifier.value;

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greet Row
              Row(
                children: [
                  GestureDetector(
                    onTap: () => CoachProfileModal.show(context, onSelectTab: _switchTab),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF8440DF), width: 2),
                      ),
                      child: ClipOval(
                        child: Image.network(
                          'https://images.unsplash.com/photo-1594381898411-846e7d193883?auto=format&fit=crop&w=400&q=80',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const CircleAvatar(
                            backgroundColor: Color(0xFF7C3AED),
                            child: Text('GM', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Good Morning,', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                        Text(
                          '$coachName 👋',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'ClashDisplay',
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _switchTab(1),
                    icon: const Icon(Icons.calendar_month_outlined, size: 20, color: Color(0xFF7135C7)),
                  ),
                  IconButton(
                    onPressed: () => CoachAlertsDialog.show(context),
                    icon: const Icon(Icons.notifications_none_rounded, size: 20, color: Color(0xFF64748B)),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Trainer Overview 2x2 Grid
              const Text(
                'TRAINER OVERVIEW',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF777777),
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(child: _buildMetricCard('Sessions today', '${sessions.length}', Icons.event_available_rounded)),
                  const SizedBox(width: 10),
                  Expanded(child: _buildMetricCard('My members', '${members.length}', Icons.people_outline_rounded)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _buildMetricCard('Completed', '$completedCount', Icons.check_circle_outline_rounded)),
                  const SizedBox(width: 10),
                  Expanded(child: _buildMetricCard('Group classes', '1', Icons.fitness_center_rounded)),
                ],
              ),

              const SizedBox(height: 12),

              // Earnings & Commission Quick Card
              InkWell(
                onTap: () => CoachEarningsDialog.show(context),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF251738), Color(0xFF381B53)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFD4B151), width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFD4B151).withValues(alpha: 0.12),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD4B151).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.account_balance_wallet_rounded, size: 20, color: Color(0xFFF3D580)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              '₹48,500 Earned this Month',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'ClashDisplay',
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Gold Tier · 70% Share · Next payout Dec 5',
                              style: TextStyle(fontSize: 11, color: Color(0xFFCBD5E1)),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD4B151),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'View',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF221334),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Today's Session Plan (Hero Banner)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFF8FC), Color(0xFFF9F9FB)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "TODAY'S SESSION PLAN",
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF777777), letterSpacing: 0.8),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      nextIndex < 0
                          ? 'All sessions complete'
                          : (sessions[nextIndex].customPlan?.title ?? 'Upper body strength'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF951745),
                        fontFamily: 'ClashDisplay',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      nextIndex < 0
                          ? 'Today’s coaching is complete.'
                          : '${sessions[nextIndex].time} · ${sessions[nextIndex].memberIndex == 2 ? 'Group class' : members[sessions[nextIndex].memberIndex].name}',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: () {
                        if (nextIndex < 0) {
                          _switchTab(1);
                        } else {
                          final clientName = sessions[nextIndex].memberIndex == 2
                              ? 'Group Class'
                              : members[sessions[nextIndex].memberIndex].name;
                          CoachSessionDialog.show(
                            context,
                            sessionIndex: nextIndex,
                            session: sessions[nextIndex],
                            clientName: clientName,
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF991648),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                      child: Text(
                        nextIndex < 0 ? 'View schedule' : 'Open session',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, fontFamily: 'ClashDisplay'),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Explore Schedule Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE0DFE4)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0EAFA),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: const Icon(Icons.calendar_month_rounded, color: Color(0xFF813ADB), size: 18),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Training & Class Schedule',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, fontFamily: 'ClashDisplay', color: Color(0xFF0F172A)),
                              ),
                              Text('Strength · Mobility · 1-on-1 PT', style: TextStyle(fontSize: 12, color: Color(0xFF666375))),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${sessions.length} sessions today', style: const TextStyle(fontSize: 13, color: Color(0xFF334155))),
                        ElevatedButton(
                          onPressed: () => _switchTab(1),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF813CE3),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          ),
                          child: const Text('Explore', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, fontFamily: 'ClashDisplay')),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Member Overview
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'MEMBER OVERVIEW',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF777777), letterSpacing: 0.8),
                  ),
                  InkWell(
                    onTap: () => _switchTab(2),
                    child: const Text('View all', style: TextStyle(fontSize: 12, color: Color(0xFF7C3AED), fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: members.map((m) {
                    return InkWell(
                      onTap: () => setState(() => _activeMemberId = m.id),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: _getAvatarBg(m.id),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  m.initials,
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _getAvatarFg(m.id)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    m.name,
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
                                  ),
                                  Text(m.goal, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded, size: 20, color: Color(0xFF94A3B8)),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 120),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE8E6EE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: const Color(0xFF777777)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF777777), letterSpacing: 0.5),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              fontFamily: 'ClashDisplay',
              color: Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 1: SCHEDULE VIEW
  // ==========================================
  Widget _buildScheduleTab() {
    return ValueListenableBuilder<List<CoachSession>>(
      valueListenable: CoachStudioService.sessionsNotifier,
      builder: (context, sessions, _) {
        final members = CoachStudioService.membersNotifier.value;
        final filtered = sessions.where((s) {
          if (_sessionFilter == 'All') return true;
          return s.type == _sessionFilter;
        }).toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              const Text(
                'Schedule',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'ClashDisplay',
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 14),

              // Calendar Week Selector
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('November 2026', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'ClashDisplay')),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(7, (i) {
                        final isSelected = _selectedDayIndex == i;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedDayIndex = i),
                          child: Container(
                            width: 42,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xFF7039C9) : const Color(0xFFF7F5FA),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  _weekDays[i],
                                  style: TextStyle(fontSize: 11, color: isSelected ? Colors.white : const Color(0xFF64748B)),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${20 + i}',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: 'ClashDisplay',
                                    color: isSelected ? Colors.white : const Color(0xFF0F172A),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Filter Chips
              const Text(
                'SESSION TYPE',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF777777), letterSpacing: 0.8),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['All', '1-on-1 PT', 'Group class'].map((type) {
                  final isSelected = _sessionFilter == type;
                  return ChoiceChip(
                    label: Text(type),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _sessionFilter = type),
                    selectedColor: const Color(0xFF7039C9),
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : const Color(0xFF334155),
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(color: isSelected ? const Color(0xFF7039C9) : const Color(0xFFE7E3ED)),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              // Agenda Section
              Text(
                '${_weekDays[_selectedDayIndex].toUpperCase()}, ${20 + _selectedDayIndex} NOVEMBER',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF777777), letterSpacing: 0.8),
              ),
              const SizedBox(height: 8),

              if (_selectedDayIndex != 0 || filtered.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: const Center(
                    child: Text(
                      'No sessions scheduled for this selection.',
                      style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                    ),
                  ),
                )
              else
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: filtered.map((s) {
                      final sIdx = sessions.indexOf(s);
                      final clientName = s.memberIndex == 2
                          ? 'Group · 8 booked'
                          : members[s.memberIndex].name;
                      final plan = s.customPlan ??
                          CoachStudioService.templatePlans[s.memberIndex.clamp(0, 2)];

                      return InkWell(
                        onTap: () {
                          CoachSessionDialog.show(
                            context,
                            sessionIndex: sIdx,
                            session: s,
                            clientName: s.memberIndex == 2 ? 'Group Class' : members[s.memberIndex].name,
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Text(
                                s.time,
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF62596D)),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      plan.title,
                                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
                                    ),
                                    Text('$clientName · ${s.duration}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: s.isCompleted
                                      ? const Color(0xFFDCFCE7)
                                      : s.isInProgress
                                          ? const Color(0xFFFEF3C7)
                                          : const Color(0xFFF1EAFA),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  s.isScheduled ? s.type : s.status,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: s.isCompleted
                                        ? const Color(0xFF15803D)
                                        : s.isInProgress
                                            ? const Color(0xFFB45309)
                                            : const Color(0xFF64419D),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

              const SizedBox(height: 120),
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // TAB 2: MEMBERS VIEW
  // ==========================================
  Widget _buildMembersTab() {
    return ValueListenableBuilder<List<CoachMember>>(
      valueListenable: CoachStudioService.membersNotifier,
      builder: (context, members, _) {
        final query = _memberSearchQuery.trim().toLowerCase();
        final filtered = members.where((m) {
          final matchesQuery = query.isEmpty ||
              m.name.toLowerCase().contains(query) ||
              m.goal.toLowerCase().contains(query);
          if (!matchesQuery) return false;

          if (_memberSegmentFilter == 'All') return true;
          if (_memberSegmentFilter == '1-on-1 PT') return m.isPTClient;
          if (_memberSegmentFilter == 'Fat Loss') {
            return m.goal.toLowerCase().contains('fat') || m.tags.contains('Fat Loss');
          }
          if (_memberSegmentFilter == 'Hypertrophy') {
            return m.goal.toLowerCase().contains('strength') ||
                m.goal.toLowerCase().contains('hypertrophy') ||
                m.tags.contains('Hypertrophy');
          }
          if (_memberSegmentFilter == 'At-Risk') {
            return m.tags.contains('At-Risk') || !m.isPTClient;
          }
          return true;
        }).toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'My Members',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'ClashDisplay',
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 14),

              // Search input
              TextField(
                onChanged: (val) => setState(() => _memberSearchQuery = val),
                decoration: InputDecoration(
                  hintText: 'Search by name or goal',
                  hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                  prefixIcon: const Icon(Icons.search, size: 20, color: Color(0xFF94A3B8)),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.all(14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // Client Segmentation Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['All', '1-on-1 PT', 'Fat Loss', 'Hypertrophy', 'At-Risk'].map((seg) {
                    final isSelected = _memberSegmentFilter == seg;
                    final count = seg == 'All'
                        ? members.length
                        : members.where((m) {
                            if (seg == '1-on-1 PT') return m.isPTClient;
                            if (seg == 'Fat Loss') {
                              return m.goal.toLowerCase().contains('fat') || m.tags.contains('Fat Loss');
                            }
                            if (seg == 'Hypertrophy') {
                              return m.goal.toLowerCase().contains('strength') || m.tags.contains('Hypertrophy');
                            }
                            if (seg == 'At-Risk') {
                              return m.tags.contains('At-Risk') || !m.isPTClient;
                            }
                            return true;
                          }).length;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('$seg ($count)'),
                        selected: isSelected,
                        onSelected: (_) => setState(() => _memberSegmentFilter = seg),
                        selectedColor: const Color(0xFF7039C9),
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : const Color(0xFF334155),
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          fontSize: 11,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: isSelected ? const Color(0xFF7039C9) : const Color(0xFFE2E8F0),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 20),

              Text(
                'ASSIGNED MEMBERS · ${filtered.length}',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF777777), letterSpacing: 0.8),
              ),
              const SizedBox(height: 10),

              if (filtered.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: const Center(
                    child: Text('No matching members for this filter.', style: TextStyle(color: Color(0xFF64748B))),
                  ),
                )
              else
                ...filtered.map((m) {
                  final planTitle = m.customPlan?.title ??
                      CoachStudioService.templatePlans[m.assignedPlanIndex.clamp(0, 2)].title;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: InkWell(
                      onTap: () => setState(() => _activeMemberId = m.id),
                      borderRadius: BorderRadius.circular(18),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: _getAvatarBg(m.id),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      m.initials,
                                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _getAvatarFg(m.id)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        m.name,
                                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, fontFamily: 'ClashDisplay', color: Color(0xFF0F172A)),
                                      ),
                                      Text(
                                        m.isPTClient ? '1-on-1 PT · ${m.goal}' : m.goal,
                                        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded, size: 22, color: Color(0xFF877E91)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              children: m.tags.map((tag) {
                                final isPT = tag == '1-on-1 PT';
                                final isRisk = tag == 'At-Risk';
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: isRisk
                                        ? const Color(0xFFFEE2E2)
                                        : isPT
                                            ? const Color(0xFFF1EAFA)
                                            : const Color(0xFFEFF6FF),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    tag,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: isRisk
                                          ? const Color(0xFFDC2626)
                                          : isPT
                                              ? const Color(0xFF7039C9)
                                              : const Color(0xFF2563EB),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const Divider(color: Color(0xFFF1F0F5), height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '🏋️ $planTitle',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 11, color: Color(0xFF564E63), fontWeight: FontWeight.w600),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '🥗 ${m.assignedDietPlan.calories} kcal',
                                  style: const TextStyle(fontSize: 11, color: Color(0xFF16A34A), fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),

              const SizedBox(height: 120),
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // TAB 3: PLANS VIEW
  // ==========================================
  Widget _buildPlansTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Workout Plans',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              fontFamily: 'ClashDisplay',
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 16),

          // Workout Library Rail
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'WORKOUT LIBRARY (TAP TO ASSIGN)',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF777777), letterSpacing: 0.8),
              ),
              InkWell(
                onTap: () => CoachAddUpcomingDialog.show(context),
                child: const Text(
                  '+ Schedule workout',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF7039C9)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          SizedBox(
            height: 185,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: WorkoutLibraryService.programs.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final prog = WorkoutLibraryService.programs[i];
                return GestureDetector(
                  onTap: () => CoachAssignProgramDialog.show(context, program: prog),
                  child: Container(
                    width: 250,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      image: DecorationImage(
                        image: AssetImage(prog.imageBanner),
                        fit: BoxFit.cover,
                        colorFilter: ColorFilter.mode(Colors.black.withValues(alpha: 0.5), BlendMode.darken),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF813BE3),
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Text(
                                prog.category.toUpperCase(),
                                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: const Text(
                                'Assign',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          prog.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: 'ClashDisplay'),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${prog.exercises.length} exercises · ${prog.durationMinutes} min · Tap to assign',
                          style: const TextStyle(fontSize: 11, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 22),

          // Category Chips
          Wrap(
            spacing: 8,
            children: ['All', 'Strength', 'Mobility', 'Conditioning'].map((cat) {
              final isSelected = _planCategoryFilter == cat;
              return ChoiceChip(
                label: Text(cat),
                selected: isSelected,
                onSelected: (_) => setState(() => _planCategoryFilter = cat),
                selectedColor: const Color(0xFF7039C9),
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF334155),
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: isSelected ? const Color(0xFF7039C9) : const Color(0xFFE7E3ED)),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 20),

          const Text(
            'TEMPLATE PLANS',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF777777), letterSpacing: 0.8),
          ),
          const SizedBox(height: 8),

          ValueListenableBuilder<List<CoachMember>>(
            valueListenable: CoachStudioService.membersNotifier,
            builder: (context, members, _) {
              final plans = CoachStudioService.templatePlans.asMap().entries.where((entry) {
                if (_planCategoryFilter == 'All') return true;
                return entry.value.category.toLowerCase() == _planCategoryFilter.toLowerCase();
              }).toList();

              return Column(
                children: plans.map((entry) {
                  final idx = entry.key;
                  final p = entry.value;
                  final assignedCount = members.where((m) => m.assignedPlanIndex == idx).length;

                  final isTone0 = idx == 0;
                  final isTone1 = idx == 1;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      gradient: isTone0
                          ? const LinearGradient(
                              colors: [Color(0xFF432565), Color(0xFF7953A0)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: isTone0
                          ? null
                          : isTone1
                              ? const Color(0xFFE4EFE9)
                              : const Color(0xFFF3E7DC),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: InkWell(
                      onTap: () => CoachPlanDialog.show(context, planIndex: idx, plan: p),
                      borderRadius: BorderRadius.circular(18),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.category.toUpperCase(),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isTone0
                                    ? Colors.white70
                                    : isTone1
                                        ? const Color(0xFF284E3E)
                                        : const Color(0xFF62432D),
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              p.title,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'ClashDisplay',
                                color: isTone0
                                    ? Colors.white
                                    : isTone1
                                        ? const Color(0xFF1E3A2F)
                                        : const Color(0xFF4A3322),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${p.exercises.length} exercises · ${p.duration}',
                              style: TextStyle(
                                fontSize: 13,
                                color: isTone0
                                    ? Colors.white70
                                    : isTone1
                                        ? const Color(0xFF3B6B56)
                                        : const Color(0xFF7A583E),
                              ),
                            ),
                            const Divider(height: 24, color: Colors.black12),
                            Text(
                              '$assignedCount assigned · View plan & assign',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isTone0
                                    ? Colors.white
                                    : isTone1
                                        ? const Color(0xFF1E3A2F)
                                        : const Color(0xFF4A3322),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),

          const SizedBox(height: 120),
        ],
      ),
    );
  }
}
