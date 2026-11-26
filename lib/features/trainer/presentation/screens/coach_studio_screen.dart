import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/home/presentation/widgets/notification_icon.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/avatar_upload_modal.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_add_upcoming_dialog.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_alerts_dialog.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_assign_program_dialog.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_earnings_dialog.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_member_profile_view.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_profile_modal.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_session_dialog.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/workout/models/workout_program.dart';
import 'package:fitnessapp/features/workout/services/workout_library_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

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
  int _selectedDayIndex = 0; // 0 (Mon) to 6 (Sun)
  String _sessionFilter = 'All'; // 'All', '1-on-1 PT', 'Group class'
  static const List<String> _weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const List<String> _monthNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];

  // Members Tab state
  String _memberSearchQuery = '';
  String _memberSegmentFilter = 'All'; // 'All', '1-on-1 PT', 'Fat Loss', 'Hypertrophy', 'At-Risk'
  String _segmentationMode = 'Focus'; // 'Focus' (Training Focus), 'Tier' (Subscription Tier), 'All' (All Members)

  // Plans Tab state
  String _planCategoryFilter = 'All'; // 'All', 'Strength', 'Mobility', 'Conditioning'
  int _selectedPlanClientId = 0; // Default to Anagh Sanil (id: 0)

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initialTab;
    _selectedDayIndex = (DateTime.now().weekday - 1).clamp(0, 6);
    CoachStudioService.initialize();
  }

  void _switchTab(int index) {
    setState(() {
      _currentTab = index;
      _activeMemberId = null;
    });
  }

  Color _getAvatarBg(int id) {
    const colors = [
      Color(0xFFE9E2FA),
      Color(0xFFE1EEEA),
      Color(0xFFF7E5D8),
      Color(0xFFFEE2E2),
      Color(0xFFFEF3C7),
    ];
    return colors[id % colors.length];
  }

  Color _getAvatarFg(int id) {
    const colors = [
      Color(0xFF654799),
      Color(0xFF36665B),
      Color(0xFF955C38),
      Color(0xFF991B1B),
      Color(0xFF92400E),
    ];
    return colors[id % colors.length];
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
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () => _switchTab(1),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppRadii.full),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0F000000),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                      border: Border.all(
                        color: const Color(0xFFEDE9FE),
                        width: 1.5,
                      ),
                    ),
                    child: const Center(
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedCalendar03,
                        size: 20.0,
                        color: Color(0xFF7C3AED),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                GestureDetector(
                  onTap: () => CoachAlertsDialog.show(context),
                  child: const NotificationIcon(hasNotification: true),
                ),
              ],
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
        // nextIndex removed
        final members = CoachStudioService.membersNotifier.value;

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greet Row
              Row(
                children: [
                  ValueListenableBuilder<String>(
                    valueListenable: ProfileImageService.coachAvatarNotifier,
                    builder: (context, activeAvatar, _) {
                      return GestureDetector(
                        onTap: () => CoachProfileModal.show(context, onSelectTab: _switchTab),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFF8440DF), width: 2),
                              ),
                              child: ClipOval(
                                child: ProfileImageService.buildAvatarWidget(
                                  activeAvatar,
                                  size: 44,
                                  fallback: const CircleAvatar(
                                    backgroundColor: Color(0xFF7C3AED),
                                    child: Text('GM', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              right: -1,
                              bottom: -1,
                              child: GestureDetector(
                                onTap: () => AvatarUploadModal.show(context, isCoach: true),
                                child: Container(
                                  width: 17,
                                  height: 17,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF8440DF),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 1.5),
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt_rounded,
                                    size: 9,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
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

              // Today's Session Plan (Hero Banner with Dumbbell Graphic)
              Builder(
                builder: (context) {
                  final now = DateTime.now();
                  final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
                  final todaySessions = sessions.where((s) => s.status != 'Cancelled' && (s.date.isEmpty || s.date == todayStr)).toList();
                  final todayNextIndex = todaySessions.indexWhere((s) => !s.isCompleted);

                  final activeSession = todayNextIndex >= 0 ? todaySessions[todayNextIndex] : null;
                  final activeMember = (activeSession != null && activeSession.memberIndex < members.length)
                      ? members[activeSession.memberIndex]
                      : null;
                  final sessionTitle = (activeSession != null && activeSession.title.isNotEmpty)
                      ? activeSession.title
                      : (activeSession?.customPlan?.title ??
                          activeMember?.customPlan?.title ??
                          (activeMember?.assignedProgramId != null && activeMember!.assignedProgramId!.isNotEmpty
                              ? WorkoutLibraryService.getProgramById(activeMember.assignedProgramId!).title
                              : '1-on-1 PT Session'));
                  final activeClientName = (activeSession != null && activeSession.clientName.isNotEmpty)
                      ? activeSession.clientName
                      : (activeSession?.memberIndex == 2 ? 'Group class' : (activeMember?.name ?? 'Anagh Sanil'));

                  return Container(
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
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "TODAY'S SESSION PLAN",
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF777777), letterSpacing: 0.8),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                todayNextIndex < 0 ? 'All sessions complete' : sessionTitle,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF951745),
                                  fontFamily: 'ClashDisplay',
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                todayNextIndex < 0
                                    ? 'Today’s coaching is complete.'
                                    : '${activeSession?.time ?? ''} · $activeClientName',
                                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                              ),
                              const SizedBox(height: 14),
                              ElevatedButton(
                                onPressed: () {
                                  if (todayNextIndex < 0 || activeSession == null) {
                                    _switchTab(1);
                                  } else {
                                    final origIndex = sessions.indexOf(activeSession);
                                    CoachSessionDialog.show(
                                      context,
                                      sessionIndex: origIndex >= 0 ? origIndex : 0,
                                      session: activeSession,
                                      clientName: activeClientName,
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
                                  todayNextIndex < 0 ? 'View schedule' : 'Open session',
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, fontFamily: 'ClashDisplay'),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Image.asset(
                          'assets/images/dumbell.png',
                          height: 105,
                          fit: BoxFit.contain,
                        ),
                      ],
                    ),
                  );
                },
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
                        Builder(
                          builder: (context) {
                            final now = DateTime.now();
                            final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
                            final count = sessions.where((s) => s.status != 'Cancelled' && (s.date.isEmpty || s.date == todayStr)).length;
                            return Text('$count sessions today', style: const TextStyle(fontSize: 13, color: Color(0xFF334155)));
                          },
                        ),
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
        final now = DateTime.now();
        final monday = now.subtract(Duration(days: now.weekday - 1));
        final weekDates = List.generate(7, (i) => monday.add(Duration(days: i)));
        final todayIndex = (now.weekday - 1).clamp(0, 6);
        final selectedDate = weekDates[_selectedDayIndex.clamp(0, 6)];
        final selectedDateStr = '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';
        
        final monthYearTitle = '${_monthNames[selectedDate.month - 1]} ${selectedDate.year}';

        final filtered = sessions.where((s) {
          if (_sessionFilter != 'All' && s.type != _sessionFilter) return false;
          if (s.status == 'Cancelled') return false;
          if (s.date.isNotEmpty) return s.date == selectedDateStr;
          return _selectedDayIndex == todayIndex;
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
                    Text(monthYearTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'ClashDisplay')),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(7, (i) {
                        final isSelected = _selectedDayIndex == i;
                        final dayDate = weekDates[i];
                        final isToday = i == todayIndex;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedDayIndex = i),
                          child: Container(
                            width: 42,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xFF7039C9) : const Color(0xFFF7F5FA),
                              borderRadius: BorderRadius.circular(12),
                              border: isToday && !isSelected
                                  ? Border.all(color: const Color(0xFF7039C9), width: 1.2)
                                  : null,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  _weekDays[i],
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: isToday ? FontWeight.w700 : FontWeight.normal,
                                    color: isSelected ? Colors.white : const Color(0xFF64748B),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${dayDate.day}',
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
                '${_weekDays[_selectedDayIndex].toUpperCase()}, ${selectedDate.day} ${_monthNames[selectedDate.month - 1].toUpperCase()}',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF777777), letterSpacing: 0.8),
              ),
              const SizedBox(height: 8),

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
                      final clientName = s.clientName.isNotEmpty
                          ? s.clientName
                          : (s.memberIndex == 2
                              ? 'Group · 8 booked'
                              : (s.memberIndex < members.length ? members[s.memberIndex].name : 'Client'));
                      final planTitle = s.title.isNotEmpty
                          ? s.title
                          : (s.customPlan?.title ??
                              CoachStudioService.templatePlans[s.memberIndex.clamp(0, 2)].title);

                      return InkWell(
                        onTap: () {
                          CoachSessionDialog.show(
                            context,
                            sessionIndex: sIdx,
                            session: s,
                            clientName: s.clientName.isNotEmpty
                                ? s.clientName
                                : (s.memberIndex == 2 ? 'Group Class' : (s.memberIndex < members.length ? members[s.memberIndex].name : 'Client')),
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
                                      planTitle,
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
  // TAB 2: MEMBERS VIEW (CLIENT SEGMENTATION)
  // ==========================================
  Widget _buildMembersTab() {
    return ValueListenableBuilder<List<CoachMember>>(
      valueListenable: CoachStudioService.membersNotifier,
      builder: (context, members, _) {
        final query = _memberSearchQuery.trim().toLowerCase();
        final searchFiltered = members.where((m) {
          if (query.isEmpty) return true;
          return m.name.toLowerCase().contains(query) ||
              m.goal.toLowerCase().contains(query) ||
              m.trainingFocus.toLowerCase().contains(query) ||
              m.subscriptionTier.toLowerCase().contains(query);
        }).toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Client Segmentation',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'ClashDisplay',
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDE9FE),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${members.length} Total',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF7C3AED),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Search input
              TextField(
                onChanged: (val) => setState(() => _memberSearchQuery = val),
                decoration: InputDecoration(
                  hintText: 'Search by client, focus, or tier...',
                  hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                  prefixIcon: const Icon(Icons.search, size: 20, color: Color(0xFF94A3B8)),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Primary Segmentation Mode Switcher (Pill Toggle)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    _buildSegmentModeTab('Focus', 'Training Focus', Icons.fitness_center_rounded),
                    _buildSegmentModeTab('Tier', 'Subscription Tier', Icons.stars_rounded),
                    _buildSegmentModeTab('All', 'All Clients', Icons.groups_rounded),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Content based on selected segmentation mode
              if (_segmentationMode == 'Focus')
                _buildTrainingFocusGroupedView(searchFiltered)
              else if (_segmentationMode == 'Tier')
                _buildSubscriptionTierGroupedView(searchFiltered)
              else
                _buildAllMembersView(members, searchFiltered),

              const SizedBox(height: 120),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSegmentModeTab(String key, String title, IconData icon) {
    final isSelected = _segmentationMode == key;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _segmentationMode = key),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: isSelected ? const Color(0xFF7039C9) : const Color(0xFF64748B),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? const Color(0xFF0F172A) : const Color(0xFF64748B),
                    fontFamily: 'ClashDisplay',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Grouped by Training Focus
  Widget _buildTrainingFocusGroupedView(List<CoachMember> list) {
    const focusGroups = [
      {
        'title': 'Strength & Hypertrophy',
        'icon': Icons.fitness_center_rounded,
        'color': Color(0xFF7C3AED),
        'bg': Color(0xFFEDE9FE),
        'desc': 'Heavy compound lifting & muscle hypertrophy'
      },
      {
        'title': 'Fat Loss & Shred',
        'icon': Icons.local_fire_department_rounded,
        'color': Color(0xFFEA580C),
        'bg': Color(0xFFFFEDD5),
        'desc': 'Caloric deficit, metabolic conditioning & intervals'
      },
      {
        'title': 'Mobility & Rehab',
        'icon': Icons.self_improvement_rounded,
        'color': Color(0xFF0D9488),
        'bg': Color(0xFFCCFBF1),
        'desc': 'Joint range of motion & injury prevention'
      },
      {
        'title': 'Endurance & Cardio',
        'icon': Icons.bolt_rounded,
        'color': Color(0xFF2563EB),
        'bg': Color(0xFFDBEAFE),
        'desc': 'Stamina, cadence pacing & aerobic capacity'
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: focusGroups.map((grp) {
        final title = grp['title'] as String;
        final icon = grp['icon'] as IconData;
        final color = grp['color'] as Color;
        final bg = grp['bg'] as Color;
        final desc = grp['desc'] as String;

        final groupMembers = list.where((m) {
          final f = m.trainingFocus.toLowerCase();
          if (title == 'Strength & Hypertrophy') {
            return f.contains('strength') || f.contains('hypertrophy');
          }
          if (title == 'Fat Loss & Shred') {
            return f.contains('fat') || f.contains('shred') || m.goal.toLowerCase().contains('fat');
          }
          if (title == 'Mobility & Rehab') {
            return f.contains('mobility') || f.contains('rehab') || m.goal.toLowerCase().contains('mobility');
          }
          if (title == 'Endurance & Cardio') {
            return f.contains('endurance') || f.contains('cardio') || m.goal.toLowerCase().contains('endurance');
          }
          return f == title.toLowerCase();
        }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 8, bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: color.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(icon, size: 18, color: color),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: color,
                            letterSpacing: 0.8,
                          ),
                        ),
                        Text(
                          desc,
                          style: TextStyle(fontSize: 10, color: color.withValues(alpha: 0.8)),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${groupMembers.length}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (groupMembers.isEmpty)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Center(
                  child: Text(
                    'No clients currently assigned to $title.',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                  ),
                ),
              )
            else
              ...groupMembers.map((m) => _buildMemberCard(m)),
          ],
        );
      }).toList(),
    );
  }

  // Grouped by Subscription Tier
  Widget _buildSubscriptionTierGroupedView(List<CoachMember> list) {
    const tierGroups = [
      {
        'tier': 'Elite 1-on-1 PT',
        'badge': '⭐ ELITE 1-ON-1 PT',
        'color': Color(0xFFB45309),
        'bg': Color(0xFFFEF3C7),
        'desc': 'Dedicated coaching, customized workout programming & daily macros'
      },
      {
        'tier': 'Pro Coaching',
        'badge': '💎 PRO COACHING',
        'color': Color(0xFF7C3AED),
        'bg': Color(0xFFEDE9FE),
        'desc': 'Personalized workout library protocols & bi-weekly check-ins'
      },
      {
        'tier': 'Basic Gym Access',
        'badge': '🎯 BASIC ACCESS',
        'color': Color(0xFF0369A1),
        'bg': Color(0xFFE0F2FE),
        'desc': 'General gym floor access & group class reservations'
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: tierGroups.map((grp) {
        final tier = grp['tier'] as String;
        final badge = grp['badge'] as String;
        final color = grp['color'] as Color;
        final bg = grp['bg'] as Color;
        final desc = grp['desc'] as String;

        final tierMembers = list.where((m) {
          if (tier == 'Elite 1-on-1 PT') {
            return m.subscriptionTier == 'Elite 1-on-1 PT' || (m.isPTClient && m.subscriptionTier.isEmpty);
          }
          if (tier == 'Pro Coaching') {
            return m.subscriptionTier == 'Pro Coaching';
          }
          return m.subscriptionTier == 'Basic Gym Access' || (!m.isPTClient && m.subscriptionTier != 'Pro Coaching');
        }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 8, bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: color.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          badge,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: color,
                            letterSpacing: 0.8,
                          ),
                        ),
                        Text(
                          desc,
                          style: TextStyle(fontSize: 10, color: color.withValues(alpha: 0.8)),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${tierMembers.length} Clients',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (tierMembers.isEmpty)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Center(
                  child: Text(
                    'No clients in $tier.',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                  ),
                ),
              )
            else
              ...tierMembers.map((m) => _buildMemberCard(m)),
          ],
        );
      }).toList(),
    );
  }

  // Flat All Members View with Filter Chips
  Widget _buildAllMembersView(List<CoachMember> allMembers, List<CoachMember> filtered) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['All', '1-on-1 PT', 'Fat Loss', 'Hypertrophy', 'Mobility', 'At-Risk'].map((seg) {
              final isSelected = _memberSegmentFilter == seg;
              final count = seg == 'All'
                  ? allMembers.length
                  : allMembers.where((m) {
                      if (seg == '1-on-1 PT') return m.isPTClient;
                      if (seg == 'Fat Loss') {
                        return m.goal.toLowerCase().contains('fat') ||
                            m.trainingFocus.toLowerCase().contains('fat') ||
                            m.tags.contains('Fat Loss');
                      }
                      if (seg == 'Hypertrophy') {
                        return m.goal.toLowerCase().contains('strength') ||
                            m.trainingFocus.toLowerCase().contains('hypertrophy') ||
                            m.tags.contains('Hypertrophy');
                      }
                      if (seg == 'Mobility') {
                        return m.goal.toLowerCase().contains('mobility') ||
                            m.trainingFocus.toLowerCase().contains('mobility');
                      }
                      if (seg == 'At-Risk') {
                        return m.tags.contains('At-Risk');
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

        const SizedBox(height: 16),

        Text(
          'MATCHING MEMBERS · ${filtered.length}',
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
          ...filtered.map((m) => _buildMemberCard(m)),
      ],
    );
  }

  // Enhanced Member Card with Tier Badge & Training Focus Pill
  Widget _buildMemberCard(CoachMember m) {
    final planTitle = m.customPlan?.title ??
        (m.assignedPlanIndex >= 0 && m.assignedPlanIndex < CoachStudioService.templatePlans.length
            ? CoachStudioService.templatePlans[m.assignedPlanIndex].title
            : 'Custom Coaching Plan');

    final isElite = m.subscriptionTier == 'Elite 1-on-1 PT' || m.isPTClient;
    final isPro = m.subscriptionTier == 'Pro Coaching';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isElite ? const Color(0xFFD4B151).withValues(alpha: 0.5) : const Color(0xFFE2E8F0),
          width: isElite ? 1.2 : 1.0,
        ),
        boxShadow: isElite
            ? [
                BoxShadow(
                  color: const Color(0xFFDAB72E).withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: InkWell(
        onTap: () => setState(() => _activeMemberId = m.id),
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar, Name, Tier Badge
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
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                m.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'ClashDisplay',
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            // Tier Badge
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: isElite
                                    ? const Color(0xFFFEF3C7)
                                    : isPro
                                        ? const Color(0xFFEDE9FE)
                                        : const Color(0xFFE0F2FE),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: isElite
                                      ? const Color(0xFFD97706)
                                      : isPro
                                          ? const Color(0xFF7C3AED)
                                          : const Color(0xFF0284C7),
                                  width: 0.8,
                                ),
                              ),
                              child: Text(
                                isElite
                                    ? '⭐ Elite PT'
                                    : isPro
                                        ? '💎 Pro'
                                        : 'Basic',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  color: isElite
                                      ? const Color(0xFFB45309)
                                      : isPro
                                          ? const Color(0xFF7C3AED)
                                          : const Color(0xFF0369A1),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          m.goal,
                          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, size: 22, color: Color(0xFF877E91)),
                ],
              ),
              const SizedBox(height: 10),

              // Training Focus Pill & Tags
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  // Training Focus Pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.track_changes_rounded, size: 12, color: Color(0xFF64748B)),
                        const SizedBox(width: 4),
                        Text(
                          m.trainingFocus,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF334155),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Member Tags
                  ...m.tags.map((tag) {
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
                  }),
                ],
              ),

              const Divider(color: Color(0xFFF1F0F5), height: 18),

              // Bottom Info: Plan Title & Diet Targets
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
  }

  // ==========================================
  // TAB 3: PLANS VIEW & CLIENT PLAN MANAGEMENT
  // ==========================================

  Future<void> _confirmDeleteAssignedPlan(
    BuildContext context,
    CoachMember member,
    String planTitle,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Delete Assigned Plan?',
          style: TextStyle(fontWeight: FontWeight.w700, fontFamily: 'ClashDisplay'),
        ),
        content: Text(
          'Are you sure you want to remove "$planTitle" from ${member.name}? Their routine will reset to the gym default workout.',
          style: const TextStyle(fontSize: 13, color: Color(0xFF475569)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Delete Plan', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await CoachStudioService.removeMemberAssignedPlan(member.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Removed "$planTitle" from ${member.name}'),
            backgroundColor: const Color(0xFFDC2626),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _confirmDeleteUpcomingWorkout(
    BuildContext context,
    CoachMember member,
    CoachUpcomingWorkout workout,
    int index,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Delete Upcoming Workout?',
          style: TextStyle(fontWeight: FontWeight.w700, fontFamily: 'ClashDisplay'),
        ),
        content: Text(
          'Delete "${workout.name}" (${workout.date}) from ${member.name}\'s upcoming schedule?',
          style: const TextStyle(fontSize: 13, color: Color(0xFF475569)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await CoachStudioService.deleteUpcomingWorkout(
        memberId: member.id,
        workoutIndex: index,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Removed "${workout.name}" from ${member.name}\'s upcoming workouts'),
            backgroundColor: const Color(0xFFDC2626),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Widget _buildPlansTab() {
    return ValueListenableBuilder<List<CoachMember>>(
      valueListenable: CoachStudioService.membersNotifier,
      builder: (context, members, _) {
        if (members.isEmpty) {
          return const Center(child: Text('No clients found.'));
        }

        // Clamp selected client ID to valid member
        final selectedMember = members.firstWhere(
          (m) => m.id == _selectedPlanClientId,
          orElse: () => members.first,
        );

        final assignedProgId = selectedMember.assignedProgramId;
        final customPlan = selectedMember.customPlan;
        final hasAssignedProg = assignedProgId != null && assignedProgId.isNotEmpty;
        final WorkoutProgram? assignedProg = hasAssignedProg
            ? WorkoutLibraryService.getProgramById(assignedProgId)
            : null;
        final bool hasActivePlan = hasAssignedProg || customPlan != null;
        final String planTitle = assignedProg?.title ?? customPlan?.title ?? 'No plan assigned';
        final String planCategory = assignedProg?.category ?? customPlan?.category ?? 'General';
        final String planDuration = assignedProg != null
            ? '${assignedProg.durationMinutes} min'
            : (customPlan?.duration ?? '45 min');
        final List<String> exerciseTitles = assignedProg != null
            ? assignedProg.exercises.map((e) => e.title).toList()
            : (customPlan != null
                ? customPlan.exercises.map((e) => e.name).toList()
                : const []);

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title & Subtitle
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Workout Plans',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'ClashDisplay',
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Manage & assign client workout routines',
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ==========================================
              // 1. CLIENT SELECTOR DROPDOWN CARD
              // ==========================================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEDE9FE),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.person_pin_rounded,
                                size: 16,
                                color: Color(0xFF7C3AED),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'SELECT CLIENT TO MANAGE PLANS',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${members.length} Clients',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: selectedMember.id,
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF7C3AED)),
                          dropdownColor: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          items: members.map((m) {
                            final mHasPlan = m.customPlan != null ||
                                (m.assignedProgramId != null && m.assignedProgramId!.isNotEmpty);
                            return DropdownMenuItem<int>(
                              value: m.id,
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: _getAvatarBg(m.id),
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      m.initials,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF1E293B),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          m.name,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF0F172A),
                                          ),
                                        ),
                                        Text(
                                          '${m.subscriptionTier} · ${m.trainingFocus}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (mHasPlan) ...[
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEDE9FE),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text(
                                        'PLAN ACTIVE',
                                        style: TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF7C3AED),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedPlanClientId = val);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ==========================================
              // 2. SELECTED CLIENT'S ACTIVE WORKOUT PLAN CARD
              // ==========================================
              if (hasActivePlan) ...[
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFF7C3AED).withValues(alpha: 0.4),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF7C3AED).withValues(alpha: 0.06),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Badge & Delete Action
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAF5FF),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(17)),
                          border: Border(
                            bottom: BorderSide(color: const Color(0xFF7C3AED).withValues(alpha: 0.15)),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF7C3AED),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: const [
                                      Icon(Icons.check_circle_rounded, size: 12, color: Colors.white),
                                      SizedBox(width: 4),
                                      Text(
                                        'ACTIVE ASSIGNED PLAN',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'for ${selectedMember.name}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF581C87),
                                  ),
                                ),
                              ],
                            ),
                            InkWell(
                              onTap: () => _confirmDeleteAssignedPlan(context, selectedMember, planTitle),
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(Icons.delete_outline_rounded, size: 16, color: Color(0xFFDC2626)),
                                    SizedBox(width: 3),
                                    Text(
                                      'Delete Plan',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFFDC2626),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Plan Content
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              planTitle,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'ClashDisplay',
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEDE9FE),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    planCategory.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF6D28D9),
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    planDuration,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF475569),
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '${exerciseTitles.length} exercises',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF475569),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Exercises List Preview
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'INCLUDED EXERCISES:',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF64748B),
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    exerciseTitles.join(' • '),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF1E293B),
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Action Buttons
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      final prog = assignedProg ??
                                          (customPlan != null
                                              ? WorkoutLibraryService.programFromCoachPlan(customPlan)
                                              : WorkoutLibraryService.defaultWorkout);
                                      context.push(
                                        AppRoutes.workoutDetails,
                                        extra: {
                                          'program': prog,
                                          'isTrainerMode': true,
                                          'targetMemberId': selectedMember.id,
                                          'targetMemberName': selectedMember.name,
                                          'coachPlan': customPlan,
                                        },
                                      );
                                    },
                                    icon: const Icon(Icons.edit_note_rounded, size: 16),
                                    label: const Text(
                                      'View & Edit Plan',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        fontFamily: 'ClashDisplay',
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF683AD1),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      elevation: 0,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    final defaultProg = assignedProg ?? WorkoutLibraryService.programs.first;
                                    CoachAssignProgramDialog.show(
                                      context,
                                      program: defaultProg,
                                      initialMemberId: selectedMember.id,
                                    );
                                  },
                                  icon: const Icon(Icons.swap_horiz_rounded, size: 15),
                                  label: const Text(
                                    'Change',
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF683AD1),
                                    side: const BorderSide(color: Color(0xFF683AD1)),
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                OutlinedButton.icon(
                                  onPressed: () => _confirmDeleteAssignedPlan(context, selectedMember, planTitle),
                                  icon: const Icon(Icons.delete_outline_rounded, size: 15, color: Color(0xFFDC2626)),
                                  label: const Text(
                                    'Delete',
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFDC2626)),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFFDC2626),
                                    side: const BorderSide(color: Color(0xFFFCA5A5)),
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // Empty state if client has no assigned plan
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEDE9FE),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.fitness_center_outlined, size: 28, color: Color(0xFF7C3AED)),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'No custom plan assigned to ${selectedMember.name}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Select any workout routine from the library below to assign it directly to ${selectedMember.name.split(' ').first}.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),

              // ==========================================
              // 3. SELECTED CLIENT'S UPCOMING PLANS SECTION
              // ==========================================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${selectedMember.name.split(' ').first.toUpperCase()}\'S UPCOMING PLANS (${selectedMember.upcomingWorkouts.length})',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF777777),
                      letterSpacing: 0.8,
                    ),
                  ),
                  InkWell(
                    onTap: () => CoachAddUpcomingDialog.show(
                      context,
                      initialMemberId: selectedMember.id,
                    ),
                    child: const Text(
                      '+ Schedule workout',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF7039C9),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              if (selectedMember.upcomingWorkouts.isEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined, size: 18, color: Color(0xFF94A3B8)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'No upcoming workouts scheduled for ${selectedMember.name}. Tap "+ Schedule workout" to add.',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: selectedMember.upcomingWorkouts.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 8),
                  itemBuilder: (context, idx) {
                    final item = selectedMember.upcomingWorkouts[idx];
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.02),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEDE9FE),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item.date,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF7C3AED),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Builder(
                                  builder: (context) {
                                    final weightStr = item.weight.trim();
                                    final weightDisplay = weightStr.isEmpty || weightStr.toLowerCase() == 'bodyweight'
                                        ? (CoachStudioService.resolveDefaultWeightForExercise(item.name) != 'Bodyweight'
                                            ? '${CoachStudioService.resolveDefaultWeightForExercise(item.name)} kg'
                                            : 'Bodyweight')
                                        : (weightStr.toLowerCase().contains('kg')
                                            ? weightStr
                                            : '$weightStr kg');
                                    final (defSets, defReps) = CoachStudioService.resolveDefaultSetsRepsForExercise(item.name);
                                    final isGeneric = (item.sets == '3' && item.reps == '10') || item.sets.isEmpty || item.reps.isEmpty;
                                    final displaySets = !isGeneric && item.sets.isNotEmpty ? item.sets : defSets;
                                    final displayReps = !isGeneric && item.reps.isNotEmpty ? item.reps : defReps;
                                    return Text(
                                      '$displaySets sets · $displayReps reps · $weightDisplay',
                                      style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => _confirmDeleteUpcomingWorkout(
                              context,
                              selectedMember,
                              item,
                              idx,
                            ),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 19,
                              color: Color(0xFFDC2626),
                            ),
                            visualDensity: VisualDensity.compact,
                            tooltip: 'Delete upcoming workout',
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
              const SizedBox(height: 22),

              // ==========================================
              // 4. WORKOUT LIBRARY RAIL (TAP TO ASSIGN)
              // ==========================================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'WORKOUT LIBRARY (TAP TO ASSIGN TO ${selectedMember.name.split(' ').first.toUpperCase()})',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF777777),
                      letterSpacing: 0.8,
                    ),
                  ),
                  InkWell(
                    onTap: () => CoachAddUpcomingDialog.show(
                      context,
                      initialMemberId: selectedMember.id,
                    ),
                    child: const Text(
                      '+ Schedule workout',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF7039C9),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              SizedBox(
                height: 185,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: WorkoutLibraryService.programs.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 12),
                  itemBuilder: (context, i) {
                    final prog = WorkoutLibraryService.programs[i];
                    final isAssignedToThis = selectedMember.assignedProgramId == prog.id ||
                        (selectedMember.customPlan != null &&
                            selectedMember.customPlan!.title.trim().toLowerCase() ==
                                prog.title.trim().toLowerCase());

                    return GestureDetector(
                      onTap: () {
                        context.push(
                          AppRoutes.workoutDetails,
                          extra: {
                            'program': prog,
                            'isTrainerMode': true,
                            'targetMemberId': selectedMember.id,
                            'targetMemberName': selectedMember.name,
                          },
                        );
                      },
                      child: Container(
                        width: 250,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: isAssignedToThis
                              ? Border.all(color: const Color(0xFF7C3AED), width: 2)
                              : null,
                          image: DecorationImage(
                            image: AssetImage(prog.imageBanner),
                            fit: BoxFit.cover,
                            colorFilter: ColorFilter.mode(
                              Colors.black.withValues(alpha: 0.5),
                              BlendMode.darken,
                            ),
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
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: () => CoachAssignProgramDialog.show(
                                    context,
                                    program: prog,
                                    initialMemberId: selectedMember.id,
                                  ),
                                  borderRadius: BorderRadius.circular(7),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: isAssignedToThis
                                          ? const Color(0xFF10B981)
                                          : Colors.white.withValues(alpha: 0.25),
                                      borderRadius: BorderRadius.circular(7),
                                    ),
                                    child: Text(
                                      isAssignedToThis ? 'Active' : 'Assign',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Text(
                              prog.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                fontFamily: 'ClashDisplay',
                              ),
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

              // ==========================================
              // 5. CATEGORY CHIPS
              // ==========================================
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['All', 'Chest', 'Back', 'Legs', 'Shoulders', 'Arms', 'Core', 'HIIT'].map((cat) {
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
                      side: BorderSide(
                        color: isSelected ? const Color(0xFF7039C9) : const Color(0xFFE7E3ED),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              // ==========================================
              // 6. CENTRAL WORKOUT PROGRAMS
              // ==========================================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'CENTRAL WORKOUT PROGRAMS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF777777),
                      letterSpacing: 0.8,
                    ),
                  ),
                  Text(
                    '${WorkoutLibraryService.programs.length} routines available',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              Builder(
                builder: (context) {
                  final filteredPrograms = WorkoutLibraryService.programs.where((p) {
                    if (_planCategoryFilter == 'All') return true;
                    return p.category.toLowerCase() == _planCategoryFilter.toLowerCase();
                  }).toList();

                  if (filteredPrograms.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: const Center(
                        child: Text(
                          'No workout routines match this category.',
                          style: TextStyle(color: Color(0xFF64748B)),
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: filteredPrograms.map((prog) {
                      final assignedMembers = members.where((m) =>
                          m.assignedProgramId == prog.id ||
                          (m.customPlan != null &&
                              m.customPlan!.title.trim().toLowerCase() ==
                                  prog.title.trim().toLowerCase())).toList();
                      final isAssignedToThisClient = assignedMembers.any((m) => m.id == selectedMember.id);
                      final isAssignedAny = assignedMembers.isNotEmpty;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isAssignedToThisClient
                                ? const Color(0xFF7C3AED)
                                : (isAssignedAny
                                    ? const Color(0xFF7C3AED).withValues(alpha: 0.4)
                                    : const Color(0xFFE2E8F0)),
                            width: isAssignedToThisClient ? 2.0 : (isAssignedAny ? 1.5 : 1.0),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: InkWell(
                          onTap: () {
                            context.push(
                              AppRoutes.workoutDetails,
                              extra: {
                                'program': prog,
                                'isTrainerMode': true,
                                'targetMemberId': selectedMember.id,
                                'targetMemberName': selectedMember.name,
                              },
                            );
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Cover Header with Badges
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(19)),
                                    child: Container(
                                      height: 135,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        image: DecorationImage(
                                          image: AssetImage(prog.imageBanner),
                                          fit: BoxFit.cover,
                                          colorFilter: ColorFilter.mode(
                                            Colors.black.withValues(alpha: 0.35),
                                            BlendMode.darken,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 12,
                                    left: 14,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF7C3AED),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        prog.category.toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                          letterSpacing: 0.6,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 12,
                                    right: 14,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.65),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: Colors.white24, width: 0.5),
                                      ),
                                      child: Text(
                                        '${prog.durationMinutes} min · ${prog.difficulty}',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              // Program Details
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      prog.title,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                        fontFamily: 'ClashDisplay',
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      prog.subtitle,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                    const SizedBox(height: 10),

                                    // Exercises Preview
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF8FAFC),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: const Color(0xFFE2E8F0)),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'EXERCISES INCLUDED:',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF64748B),
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            prog.exercises.map((e) => e.title).join(' • '),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF1E293B),
                                              height: 1.3,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    const SizedBox(height: 14),
                                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                                    const SizedBox(height: 12),

                                    // Footer: Assignment status & Assign Button
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: isAssignedToThisClient
                                              ? Row(
                                                  children: [
                                                    const Icon(
                                                      Icons.check_circle_rounded,
                                                      size: 16,
                                                      color: Color(0xFF10B981),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Flexible(
                                                      child: Text(
                                                        'Active for ${selectedMember.name.split(' ').first}',
                                                        maxLines: 1,
                                                        overflow: TextOverflow.ellipsis,
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                          fontWeight: FontWeight.w700,
                                                          color: Color(0xFF047857),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                )
                                              : (isAssignedAny
                                                  ? Row(
                                                      children: [
                                                        const Icon(
                                                          Icons.people_outline_rounded,
                                                          size: 16,
                                                          color: Color(0xFF64748B),
                                                        ),
                                                        const SizedBox(width: 6),
                                                        Flexible(
                                                          child: Text(
                                                            'Assigned to ${assignedMembers.map((m) => m.name.split(' ').first).join(', ')}',
                                                            maxLines: 1,
                                                            overflow: TextOverflow.ellipsis,
                                                            style: const TextStyle(
                                                              fontSize: 12,
                                                              fontWeight: FontWeight.w600,
                                                              color: Color(0xFF64748B),
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    )
                                                  : const Text(
                                                      'Available to assign',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color: Color(0xFF94A3B8),
                                                      ),
                                                    )),
                                        ),
                                        OutlinedButton.icon(
                                          onPressed: () {
                                            context.push(
                                              AppRoutes.workoutDetails,
                                              extra: {
                                                'program': prog,
                                                'isTrainerMode': true,
                                                'targetMemberId': selectedMember.id,
                                                'targetMemberName': selectedMember.name,
                                              },
                                            );
                                          },
                                          icon: const Icon(Icons.visibility_outlined, size: 14),
                                          label: const Text(
                                            'View Plan',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: const Color(0xFF683AD1),
                                            side: const BorderSide(color: Color(0xFFDDD6FE)),
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        ElevatedButton.icon(
                                          onPressed: () => CoachAssignProgramDialog.show(
                                            context,
                                            program: prog,
                                            initialMemberId: selectedMember.id,
                                          ),
                                          icon: const Icon(Icons.person_add_alt_1_rounded, size: 14),
                                          label: Text(
                                            isAssignedToThisClient
                                                ? 'Reassign'
                                                : 'Assign to ${selectedMember.name.split(' ').first}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              fontFamily: 'ClashDisplay',
                                            ),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(0xFF683AD1),
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                            elevation: 0,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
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
      },
    );
  }
}
