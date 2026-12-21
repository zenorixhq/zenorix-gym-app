import 'package:fitnessapp/features/community/services/community_service.dart';
import 'package:fitnessapp/features/inbody/presentation/screens/inbody_screen.dart';
import 'package:fitnessapp/features/nutrition/presentation/screens/nutrition_screen.dart';
import 'package:fitnessapp/features/nutrition/services/nutrition_service.dart';
import 'package:fitnessapp/features/profile/services/wearables_service.dart';
import 'package:fitnessapp/features/trainer/services/booking_service.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/trainer/services/gym_classes_service.dart';
import 'package:fitnessapp/features/workout/presentation/screens/workout_screen.dart';
import 'package:fitnessapp/features/workout/services/workout_service.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/ai_coach/presentation/widgets/ai_coach_sheet.dart';
import 'package:fitnessapp/features/ai_coach/presentation/widgets/mascot_stage.dart';
import 'package:fitnessapp/shared/widgets/community_floating_button.dart';
import 'package:fitnessapp/shared/widgets/native_tab_transition.dart';
import 'package:fitnessapp/shared/widgets/unit45_loading_screen.dart';
import 'package:flutter/material.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../widgets/app_bottom_navbar.dart';

class MainScreen extends StatefulWidget {
  final int initialIndex;

  const MainScreen({super.key, this.initialIndex = 0});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  late int currentIndex;
  final List<int> _tabHistory = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    currentIndex = widget.initialIndex;
    _loadInitialData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        WearablesService.isGoogleFitConnectedNotifier.value) {
      WearablesService.syncNow();
    }
  }

  Future<void> _loadInitialData() async {
    final stopwatch = Stopwatch()..start();
    try {
      await Future.wait([
        CoachStudioService.reloadFromPrefs(),
        CommunityService.initialize(),
        GymClassesService.initialize(),
        NutritionService.fetchTodayMealLogs(),
        WorkoutService.fetchRecentWorkouts(),
        BookingService.fetchMyBookings(),
      ]).timeout(const Duration(seconds: 3));
    } catch (_) {}

    final elapsed = stopwatch.elapsedMilliseconds;
    if (elapsed < 1200) {
      await Future.delayed(Duration(milliseconds: 1200 - elapsed));
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void didUpdateWidget(MainScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialIndex != oldWidget.initialIndex) {
      setState(() {
        currentIndex = widget.initialIndex;
      });
    }
  }

  void _switchTab(int index) {
    if (index == currentIndex) return;
    setState(() {
      _tabHistory.add(currentIndex);
      currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _tabHistory.isEmpty && currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_tabHistory.isNotEmpty) {
          setState(() => currentIndex = _tabHistory.removeLast());
        } else if (currentIndex != 0) {
          setState(() => currentIndex = 0);
        }
      },
      child: AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeOut,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: child,
      ),
      child: _isLoading
          ? const Scaffold(
              key: ValueKey('main-loading'),
              backgroundColor: Color(0xFF090A0B),
              body: Unit45LoadingWidget(),
            )
          : Scaffold(
              key: const ValueKey('main-content'),
              body: SafeArea(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // SCREEN CONTENT
                    NativeIndexedTabTransition(
                      currentIndex: currentIndex,
                      child: IndexedStack(
                        index: currentIndex,
                        children: [
                          HomeScreen(
                            onNavigateToInbody: () {
                              setState(() {
                                _switchTab(1);
                              });
                            },
                            onNavigateToNutrition: () {
                              setState(() {
                                _switchTab(3);
                              });
                            },
                          ),
                          const InbodyScreen(),
                          const WorkoutScreen(),
                          NutritionScreen(key: ValueKey('nutrition-$currentIndex')),
                        ],
                      ),
                    ),

                    // FLOATING LIVING ORB MASCOT TRIGGER
                    Positioned(
                      left: AppSpacing.xl,
                      bottom: 94,
                      child: SafeArea(
                        minimum: const EdgeInsets.only(bottom: 6),
                        child: MascotOrbButton(
                          size: 52,
                          onTap: () => AiCoachSheet.show(context),
                        ),
                      ),
                    ),

                    // STATIONARY FLOATING COMMUNITY & LEADERBOARD BUTTON (Home tab only)
                    if (currentIndex == 0)
                      const Positioned(
                        right: AppSpacing.xl,
                        bottom: 94,
                        child: SafeArea(
                          minimum: EdgeInsets.only(bottom: 6),
                          child: CommunityFloatingButton(),
                        ),
                      ),

                    // FLOATING NAVBAR (Rendered only once loading completes)
                    Positioned(
                      left: AppSpacing.xl,
                      right: AppSpacing.xl,
                      bottom: 0,
                      child: AppBottomNavbar(
                        currentIndex: currentIndex,
                        onTap: (index) {
                          setState(() {
                            _switchTab(index);
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ),
    );
  }
}
