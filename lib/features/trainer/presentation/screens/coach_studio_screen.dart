import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/core/constants/gym_branches.dart';
import 'package:fitnessapp/features/community/services/community_service.dart';
import 'package:fitnessapp/features/home/presentation/widgets/community_spotlight_card.dart';
import 'package:fitnessapp/features/nutrition/services/nutrition_service.dart';
import 'package:fitnessapp/features/profile/services/user_profile_service.dart';
import 'package:fitnessapp/features/trainer/data/gym_classes_data.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_add_upcoming_dialog.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_alerts_dialog.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_assign_program_dialog.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_earnings_dialog.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_header.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_member_profile_view.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_post_session_dialog.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_session_dialog.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/trainer/services/gym_classes_service.dart';
import 'package:fitnessapp/features/workout/models/workout_program.dart';
import 'package:fitnessapp/features/workout/services/workout_library_service.dart';
import 'package:fitnessapp/shared/widgets/community_floating_button.dart';
import 'package:fitnessapp/shared/widgets/native_tab_transition.dart';
import 'package:fitnessapp/shared/widgets/unit45_loading_screen.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CoachStudioScreen extends StatefulWidget {
  final int initialTab;

  const CoachStudioScreen({super.key, this.initialTab = 0});

  @override
  State<CoachStudioScreen> createState() => _CoachStudioScreenState();
}

class _CoachStudioScreenState extends State<CoachStudioScreen> {
  late int _currentTab; // 0: Home, 1: Schedule, 2: Members, 3: Plans
  int? _activeMemberId; // When non-null, shows full member profile
  bool _isLoading = true;

  // Schedule Tab state
  DateTime _selectedScheduleDate = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
  String _sessionFilter = 'All'; // 'All', '1-on-1 PT', 'Group class'
  static const List<String> _weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const List<String> _fullWeekDays = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
  ];
  static const List<String> _shortMonths = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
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
    final now = DateTime.now();
    _selectedScheduleDate = DateTime(now.year, now.month, now.day);
    _initializeCoachData();
  }

  Future<void> _initializeCoachData() async {
    final sw = Stopwatch()..start();
    try {
      await Future.wait([
        CoachStudioService.initialize(),
        CommunityService.initialize(),
        GymClassesService.initialize(),
        NutritionService.fetchTodayMealLogs(),
      ]).timeout(const Duration(seconds: 3));
    } catch (_) {}
    final elapsed = sw.elapsedMilliseconds;
    if (elapsed < 1200) {
      await Future.delayed(Duration(milliseconds: 1200 - elapsed));
    }
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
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
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeOut,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: child,
      ),
      child: _isLoading
          ? const Scaffold(
              key: ValueKey('coach-loading'),
              backgroundColor: Color(0xFF090A0B),
              body: Unit45LoadingWidget(),
            )
          : ValueListenableBuilder<UserProfile>(
              key: const ValueKey('coach-content'),
              valueListenable: UserProfileService.profileNotifier,
              builder: (context, userProfile, _) {
                final rawName = userProfile.fullName.trim();
                final coachName = rawName.toLowerCase().startsWith('coach')
                    ? rawName
                    : 'Coach $rawName';

                return Scaffold(
          backgroundColor: const Color(0xFFF7F7F7),
          body: SafeArea(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.xs),
                      child: CoachHeader(
                        coachName: coachName,
                        onTapProfile: () async {
                          final selectedTab = await context.push<int>(AppRoutes.coachProfile);
                          if (selectedTab != null && mounted) {
                            _switchTab(selectedTab);
                          }
                        },
                        onTapCalendar: () => _switchTab(1),
                        onTapAlerts: () => CoachAlertsDialog.show(context),
                      ),
                    ),
                    Expanded(
                      child: NativeTabSwitcher(
                        tabIndex: _activeMemberId != null ? (100 + _activeMemberId!) : _currentTab,
                        child: _activeMemberId != null
                            ? CoachMemberProfileView(
                                memberId: _activeMemberId!,
                                onBack: () => setState(() => _activeMemberId = null),
                              )
                            : _buildTabContent(coachName),
                      ),
                    ),
                  ],
                ),

            // Stationary Floating Gym Community & Leaderboard Button (Home tab only)
            if (_currentTab == 0 && _activeMemberId == null)
              const Positioned(
                right: AppSpacing.xl,
                bottom: 94,
                child: SafeArea(
                  minimum: EdgeInsets.only(bottom: 6),
                  child: CommunityFloatingButton(),
                ),
              ),

            // Bottom-Right Post Session Button (Schedule tab)
            if (_currentTab == 1 && _activeMemberId == null)
              Positioned(
                right: AppSpacing.xl,
                bottom: 94,
                child: SafeArea(
                  minimum: const EdgeInsets.only(bottom: 6),
                  child: FloatingActionButton.extended(
                    heroTag: 'coach_post_session_fab',
                    onPressed: () => CoachPostSessionDialog.show(
                      context,
                      trainerName: coachName,
                    ),
                    backgroundColor: const Color(0xFF683AD1),
                    foregroundColor: Colors.white,
                    elevation: 4,
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: const Text(
                      'Post session',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'ClashDisplay',
                      ),
                    ),
                  ),
                ),
              ),

            // Floating Bottom Navigation Dock (Aligned with Client AppBottomNavbar)
            Positioned(
              left: AppSpacing.xl,
              right: AppSpacing.xl,
              bottom: 0,
              child: SafeArea(
                minimum: const EdgeInsets.only(bottom: AppSpacing.xl),
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 480),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadii.xl),
                      // Golden Outer Glow matching client AppBottomNavbar
                      boxShadow: const [
                        BoxShadow(
                          color: Color.fromRGBO(182, 164, 47, 0.25),
                          blurRadius: 9.33,
                          spreadRadius: 1,
                        ),
                        BoxShadow(
                          color: Color.fromRGBO(219, 203, 96, 0.45),
                          blurRadius: 18,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.xl),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppRadii.xl),
                          border: Border.all(
                            color: const Color.fromRGBO(206, 190, 85, 1),
                            width: 2,
                          ),
                          image: const DecorationImage(
                            image: AssetImage('assets/images/navbar_bg.png'),
                            fit: BoxFit.fill,
                            opacity: 0.4,
                            colorFilter: ColorFilter.mode(
                              Color(0xFF432600),
                              BlendMode.darken,
                            ),
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppRadii.xl),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.white.withValues(alpha: 0.06),
                                Colors.black.withValues(alpha: 0.08),
                              ],
                            ),
                          ),
                          child: Row(
                            children: [
                              _buildDockItem(0, 'Home', Icons.home_rounded),
                              _buildDockItem(1, 'Schedule', Icons.calendar_month_rounded),
                              _buildDockItem(2, 'Members', Icons.groups_rounded),
                              _buildDockItem(3, 'Plans', Icons.fitness_center_rounded),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
      },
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
              AnimatedScale(
                scale: (!kIsWeb && isSelected) ? 1.18 : 1.0,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                child: Icon(
                  icon,
                  size: 19,
                  color: isSelected ? Colors.white : const Color(0xFFDFD6C8),
                ),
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
        return _buildScheduleTab(coachName);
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
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                  final todaySessions = sessions.where((s) {
                    if (s.status == 'Cancelled') return false;
                    if (s.instructor != null &&
                        s.instructor!.isNotEmpty &&
                        !s.instructor!.toLowerCase().contains('georgia')) {
                      return false;
                    }
                    return s.date.isEmpty || s.date == todayStr;
                  }).toList();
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

              const SizedBox(height: 16),

              // Unit 45 Gym Community Spotlight Card (Shared UI with Client Home)
              const CommunitySpotlightCard(),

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
                                  Row(
                                    children: [
                                      Text(m.goal, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                                      if (m.id == 0) ...[
                                        const Text(' · ', style: TextStyle(color: Color(0xFF94A3B8))),
                                        ValueListenableBuilder<Map<String, double>>(
                                          valueListenable: NutritionService.todayTotalsNotifier,
                                          builder: (context, totals, _) {
                                            final cals = (totals['calories'] ?? 0).round();
                                            return Text(
                                              '🥗 $cals kcal today',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: cals > 0 ? const Color(0xFF16A34A) : const Color(0xFF94A3B8),
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ],
                                  ),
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
  Future<void> _pickScheduleDate() async {
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 7));
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedScheduleDate,
      firstDate: first,
      lastDate: DateTime(now.year, now.month, now.day).add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF7C3AED),
              onPrimary: Colors.white,
              onSurface: Color(0xFF0F172A),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() => _selectedScheduleDate = DateTime(picked.year, picked.month, picked.day));
    }
  }

  Widget _buildScheduleTab(String coachName) {
    final activeTrainerName = coachName.replaceFirst(RegExp(r'^Coach\s+', caseSensitive: false), '').trim();

    return ValueListenableBuilder<List<CoachSession>>(
      valueListenable: CoachStudioService.sessionsNotifier,
      builder: (context, sessions, _) {
        final members = CoachStudioService.membersNotifier.value;
        final now = DateTime.now();
        final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
        final monday = _selectedScheduleDate.subtract(Duration(days: _selectedScheduleDate.weekday - 1));
        final weekDates = List.generate(7, (i) => monday.add(Duration(days: i)));
        final selectedDate = _selectedScheduleDate;
        final selectedDateStr =
            '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';

        final filtered = sessions.where((s) {
          if (!GymClassesService.isTodayOrFutureDate(s.date)) {
            return false;
          }
          if (_sessionFilter != 'All' &&
              s.type.toLowerCase() != _sessionFilter.toLowerCase()) {
            return false;
          }
          if (s.status == 'Cancelled') return false;
          if (s.instructor != null && s.instructor!.isNotEmpty) {
            final instLower = s.instructor!.toLowerCase();
            final coachLower = activeTrainerName.toLowerCase();
            if (!instLower.contains('georgia') && (coachLower.isEmpty || !instLower.contains(coachLower))) {
              return false;
            }
          }
          if (s.date.isNotEmpty) return s.date == selectedDateStr;
          return selectedDateStr == todayStr;
        }).toList();

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: 8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Header with ClashDisplay Title & 45 brand badge (aligned with Client View)
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Schedule',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'ClashDisplay',
                            color: Color(0xFF211C2A),
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () async {
                          final posted = await CoachPostSessionDialog.show(
                            context,
                            trainerName: activeTrainerName.isNotEmpty ? activeTrainerName : 'Georgia Miller',
                          );
                          if (posted != null && posted.scheduledDate != null && mounted) {
                            final parsed = DateTime.tryParse(posted.scheduledDate!);
                            if (parsed != null) {
                              setState(() {
                                _selectedScheduleDate = DateTime(parsed.year, parsed.month, parsed.day);
                              });
                            }
                          }
                        },
                        icon: const Icon(Icons.add_rounded, size: 16),
                        label: const Text(
                          'Post Session',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'ClashDisplay',
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7C3AED),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 40,
                        height: 40,
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: const Color(0xFF292330),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Image.asset(
                          'assets/images/unit45_emblem_white.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // 2. Segmented Selecting Bar for Session Type (matching Image 1)
                  _buildSegmentedSessionNav(),
                  const SizedBox(height: 18),

                  // 3. 7-Day Calendar Strip (matching Image 2)
                  _buildScheduleCalendarStrip(weekDates),
                  const SizedBox(height: 18),

                  // 4. Date Header + Calendar Picker
                  InkWell(
                    onTap: _pickScheduleDate,
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${_fullWeekDays[selectedDate.weekday - 1]}, ${selectedDate.day} ${_shortMonths[selectedDate.month - 1]}',
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'ClashDisplay',
                              color: Color(0xFF211C2A),
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.calendar_month_rounded, size: 18, color: Color(0xFF7C3AED)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 5. Individual Session Cards (matching Image 2)
                  if (filtered.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(color: const Color(0xFFEEEBF2)),
                      ),
                      child: Center(
                        child: Text(
                          'No sessions scheduled for ${_fullWeekDays[selectedDate.weekday - 1]}, ${selectedDate.day} ${_shortMonths[selectedDate.month - 1]}.',
                          style: const TextStyle(
                            fontSize: 14,
                            fontFamily: 'Satoshi',
                            color: Color(0xFF656171),
                          ),
                        ),
                      ),
                    )
                  else
                    ...filtered.map((s) {
                      final sIdx = sessions.indexOf(s);
                      final clientName = s.clientName.isNotEmpty
                          ? s.clientName
                          : (s.memberIndex == 2
                              ? 'Group · 8 booked'
                              : (s.memberIndex < members.length
                                  ? members[s.memberIndex].name
                                  : 'Client'));
                      final planTitle = s.title.isNotEmpty
                          ? s.title
                          : (s.customPlan?.title ??
                              CoachStudioService
                                  .templatePlans[s.memberIndex.clamp(0, 2)]
                                  .title);

                      final isCompleted = s.isCompleted;
                      final isInProgress = s.isInProgress;

                      final badgeBg = isCompleted
                          ? const Color(0xFFDCFCE7)
                          : isInProgress
                              ? const Color(0xFFFEF3C7)
                              : const Color(0xFFD1FAE5);
                      final badgeFg = isCompleted
                          ? const Color(0xFF15803D)
                          : isInProgress
                              ? const Color(0xFFB45309)
                              : const Color(0xFF047857);
                      final badgeText = isCompleted
                          ? 'Completed'
                          : isInProgress
                              ? 'In progress'
                              : 'Booked';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(17),
                          border: Border.all(color: const Color(0xFFEEEBF2)),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(17),
                            onTap: () {
                              CoachSessionDialog.show(
                                context,
                                sessionIndex: sIdx,
                                session: s,
                                clientName: clientName,
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 72,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          s.time,
                                          style: const TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w700,
                                            fontFamily: 'ClashDisplay',
                                            color: Color(0xFF211C2A),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          s.duration,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontFamily: 'Satoshi',
                                            color: Color(0xFF656171),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    height: 38,
                                    width: 1,
                                    color: const Color(0xFFEAE6EF),
                                    margin: const EdgeInsets.only(right: 12),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          planTitle,
                                          style: const TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w700,
                                            fontFamily: 'ClashDisplay',
                                            color: Color(0xFF211C2A),
                                            height: 1.15,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          clientName,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontFamily: 'Satoshi',
                                            color: Color(0xFF656171),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 9,
                                    ),
                                    decoration: BoxDecoration(
                                      color: badgeBg,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      badgeText,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        fontFamily: 'ClashDisplay',
                                        color: badgeFg,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),

                  const SizedBox(height: 120),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Segmented Selecting Bar for Session Type (matching Image 1)
  Widget _buildSegmentedSessionNav() {
    final tabs = ['All', '1-on-1 PT', 'Group class'];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE9E7ED),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final type = tabs[index];
          final isSelected = _sessionFilter.toLowerCase() == type.toLowerCase();
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _sessionFilter = type),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 40,
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: isSelected
                      ? const [
                          BoxShadow(
                            color: Color(0x14261733),
                            blurRadius: 5,
                            offset: Offset(0, 1),
                          )
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    type,
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: isSelected ? 'ClashDisplay' : 'Satoshi',
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w600,
                      color: isSelected
                          ? const Color(0xFF211C2A)
                          : const Color(0xFF656171),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // 7-Day Calendar Strip (matching Image 2)
  Widget _buildScheduleCalendarStrip(List<DateTime> weekDates) {
    return Row(
      children: List.generate(7, (i) {
        final dayDate = weekDates[i];
        final isSelected = _selectedScheduleDate.year == dayDate.year &&
            _selectedScheduleDate.month == dayDate.month &&
            _selectedScheduleDate.day == dayDate.day;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2.5),
            child: GestureDetector(
              onTap: () => setState(() => _selectedScheduleDate = dayDate),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF443056) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF443056)
                        : const Color(0xFFEBE7EF),
                    width: 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: const Color(0xFF443056).withOpacity(0.22),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          )
                        ]
                      : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _weekDays[i],
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'Satoshi',
                        fontWeight: FontWeight.w500,
                        color: isSelected
                            ? Colors.white.withOpacity(0.85)
                            : const Color(0xFF656171),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${dayDate.day}',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'ClashDisplay',
                        color:
                            isSelected ? Colors.white : const Color(0xFF211C2A),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  // ==========================================
  // TAB 2: MEMBERS VIEW (CLIENT SEGMENTATION)
  // ==========================================
  Widget _buildMembersTab() {
    return ValueListenableBuilder<List<CoachMember>>(
      valueListenable: CoachStudioService.membersNotifier,
      builder: (context, members, _) {
        final trainerBranch = GymBranches.shortName(
          UserProfileService.currentProfile.gymBranch,
        );
        final query = _memberSearchQuery.trim().toLowerCase();
        final searchFiltered = members.where((m) {
          // Trainers can only add/train clients in their own gym branch
          final memberBranch = GymBranches.shortName(m.gymBranch);
          if (memberBranch != trainerBranch) return false;
          if (query.isEmpty) return true;
          return m.name.toLowerCase().contains(query) ||
              m.goal.toLowerCase().contains(query) ||
              m.trainingFocus.toLowerCase().contains(query) ||
              m.subscriptionTier.toLowerCase().contains(query) ||
              m.gymBranch.toLowerCase().contains(query);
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
                    'Members',
                    style: TextStyle(
                      fontSize: 28,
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
                      '${searchFiltered.length} in $trainerBranch',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF7C3AED),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Search input
              TextField(
                onChanged: (val) => setState(() => _memberSearchQuery = val),
                decoration: InputDecoration(
                  hintText: 'Search name, focus or tier',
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
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFF7C3AED)),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Branch-scoped indicator: Trainers only train clients in their own branch
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      size: 13,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '$trainerBranch · Your Gym Branch',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'ClashDisplay',
                        color: Colors.white,
                      ),
                    ),
                  ],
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
          padding: const EdgeInsets.symmetric(vertical: 9),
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
                size: 15,
                color: isSelected ? const Color(0xFF7C3AED) : const Color(0xFF64748B),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? const Color(0xFF0F172A) : const Color(0xFF64748B),
                    fontFamily: isSelected ? 'ClashDisplay' : 'Satoshi',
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
        'desc': 'Heavy compound lifts for muscle growth',
      },
      {
        'title': 'Fat Loss & Shred',
        'icon': Icons.local_fire_department_rounded,
        'color': Color(0xFFEA580C),
        'bg': Color(0xFFFFEDD5),
        'desc': 'Calorie deficit, conditioning & intervals',
      },
      {
        'title': 'Mobility & Rehab',
        'icon': Icons.self_improvement_rounded,
        'color': Color(0xFF0D9488),
        'bg': Color(0xFFCCFBF1),
        'desc': 'Joint range of motion & injury prevention',
      },
      {
        'title': 'Endurance & Cardio',
        'icon': Icons.bolt_rounded,
        'color': Color(0xFF2563EB),
        'bg': Color(0xFFDBEAFE),
        'desc': 'Stamina, cadence pacing & aerobic capacity',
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
            Padding(
              padding: const EdgeInsets.only(top: 18, bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Icon(icon, size: 20, color: color),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'ClashDisplay',
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          desc,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                            fontFamily: 'Satoshi',
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDE9FE),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${groupMembers.length}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF7C3AED),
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
                  color: Colors.white,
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
        'badge': '⭐ Elite PT',
        'icon': Icons.star_rounded,
        'color': Color(0xFFB45309),
        'bg': Color(0xFFFEF3C7),
        'desc': 'Dedicated coaching, customized workout programming & daily macros',
      },
      {
        'tier': 'Pro Coaching',
        'badge': '💎 Pro Coaching',
        'icon': Icons.diamond_rounded,
        'color': Color(0xFF7C3AED),
        'bg': Color(0xFFEDE9FE),
        'desc': 'Personalized workout library protocols & bi-weekly check-ins',
      },
      {
        'tier': 'Basic Gym Access',
        'badge': '🎯 Basic Access',
        'icon': Icons.fitness_center_rounded,
        'color': Color(0xFF0369A1),
        'bg': Color(0xFFE0F2FE),
        'desc': 'General gym floor access & group class reservations',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: tierGroups.map((grp) {
        final tier = grp['tier'] as String;
        final icon = grp['icon'] as IconData;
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
            Padding(
              padding: const EdgeInsets.only(top: 18, bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Icon(icon, size: 20, color: color),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tier,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'ClashDisplay',
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          desc,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                            fontFamily: 'Satoshi',
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDE9FE),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${tierMembers.length}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF7C3AED),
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
                  color: Colors.white,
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

  // Enhanced Member Card with Tier Badge & Training Focus Pill matching Unit 45 design
  Widget _buildMemberCard(CoachMember m) {
    final planTitle = m.customPlan?.title ??
        (m.assignedPlanIndex >= 0 && m.assignedPlanIndex < CoachStudioService.templatePlans.length
            ? CoachStudioService.templatePlans[m.assignedPlanIndex].title
            : 'Chest & Shoulders Hypertrophy');

    final isElite = m.subscriptionTier == 'Elite 1-on-1 PT' || m.isPTClient;
    final isPro = m.subscriptionTier == 'Pro Coaching';

    // Training focus chip text
    String focusChipText = m.trainingFocus;
    if (focusChipText.isEmpty) {
      focusChipText = 'Hypertrophy';
    } else if (focusChipText.toLowerCase().contains('hypertrophy') || focusChipText.toLowerCase().contains('strength')) {
      focusChipText = 'Hypertrophy';
    } else if (focusChipText.toLowerCase().contains('fat') || focusChipText.toLowerCase().contains('shred')) {
      focusChipText = 'Fat Loss';
    } else if (focusChipText.toLowerCase().contains('mobility')) {
      focusChipText = 'Mobility';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFF1F5F9),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _activeMemberId = m.id),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Avatar, Name, Gold Tier Badge, Actions
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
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
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: _getAvatarFg(m.id),
                            fontFamily: 'ClashDisplay',
                          ),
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
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: 'ClashDisplay',
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Gold Tier Badge Pill
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: const Color(0xFFFDE68A),
                                    width: 0.8,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 11,
                                      color: Color(0xFFD97706),
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      isElite
                                          ? 'Elite PT'
                                          : isPro
                                              ? 'Pro'
                                              : 'Basic',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFFB45309),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Text(
                                m.goal,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.location_on_rounded,
                                      size: 10,
                                      color: m.gymBranch
                                              .toLowerCase()
                                              .contains('m.g')
                                          ? const Color(0xFFD4B151)
                                          : const Color(0xFF7C3AED),
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      GymBranches.shortName(m.gymBranch),
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: m.gymBranch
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
                        ],
                      ),
                    ),
                    // Message button
                    IconButton(
                      padding: const EdgeInsets.all(4),
                      constraints: const BoxConstraints(),
                      icon: const Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 22,
                        color: Color(0xFF7C3AED),
                      ),
                      tooltip: 'Message ${m.name}',
                      onPressed: () {
                        context.push(
                          AppRoutes.trainerChat,
                          extra: {
                            'trainer': gymTrainers.first,
                            'clientName': m.name,
                          },
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    // Navigation Chevron
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 22,
                      color: Color(0xFF94A3B8),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Tags Row: 1-on-1 PT (purple), Hypertrophy (blue), Active (mint)
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDE9FE),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isElite ? '1-on-1 PT' : (isPro ? 'Pro' : 'Basic'),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF7C3AED),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F2FE),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        focusChipText,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0284C7),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFCCFBF1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Active',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0D9488),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                const Divider(color: Color(0xFFF1F5F9), height: 1),
                const SizedBox(height: 10),

                // Bottom Stats Row: 🏋️ Workout Plan and 🥗 Calories
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '🏋️ $planTitle',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF475569),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ValueListenableBuilder<List<Map<String, dynamic>>>(
                      valueListenable: NutritionService.mealLogsNotifier,
                      builder: (context, logs, _) {
                        int consumedCal = 0;
                        if (m.id == 0) {
                          final now = DateTime.now();
                          for (final l in logs) {
                            final rawDt = DateTime.tryParse(l['created_at']?.toString() ?? '');
                            if (rawDt != null) {
                              final local = rawDt.toLocal();
                              if (local.year == now.year && local.month == now.month && local.day == now.day) {
                                consumedCal += (l['calories'] as num?)?.toInt() ?? 0;
                              }
                            } else {
                              consumedCal += (l['calories'] as num?)?.toInt() ?? 0;
                            }
                          }
                          if (consumedCal == 0) {
                            consumedCal = (NutritionService.todayTotalsNotifier.value['calories'] ?? 0).round();
                          }
                        } else {
                          consumedCal = m.id == 1 ? 1480 : (m.id == 2 ? 1920 : (m.id == 3 ? 1640 : 1250));
                        }

                        final targetCal = m.assignedDietPlan.calories > 0 ? m.assignedDietPlan.calories : 2450;
                        return Text(
                          '🥗 $consumedCal / $targetCal kcal',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF475569),
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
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
