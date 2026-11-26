import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/home/data/mock_user.dart';
import 'package:fitnessapp/features/home/presentation/widgets/home_header.dart';
import 'package:fitnessapp/features/home/presentation/widgets/community_spotlight_card.dart';
import 'package:fitnessapp/features/home/presentation/widgets/inbody/inbody_section.dart';
import 'package:fitnessapp/features/home/presentation/widgets/nutrition_overview_section.dart';
import 'package:fitnessapp/features/home/presentation/widgets/todays_workout_section.dart';
import 'package:fitnessapp/features/home/presentation/widgets/trainers_and_bookings_banner.dart';
import 'package:fitnessapp/features/home/presentation/widgets/upgrade_pro_card.dart';
import 'package:fitnessapp/features/nutrition/services/nutrition_service.dart';
import 'package:fitnessapp/features/trainer/services/booking_service.dart';
import 'package:fitnessapp/features/workout/services/workout_service.dart';
import 'package:fitnessapp/shared/widgets/unit45_loading_screen.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onNavigateToInbody;
  final VoidCallback onNavigateToNutrition;
  const HomeScreen({
    super.key,
    required this.onNavigateToInbody,
    required this.onNavigateToNutrition,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool hasNotification = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final stopwatch = Stopwatch()..start();
    try {
      await Future.wait([
        NutritionService.fetchTodayMealLogs(),
        WorkoutService.fetchRecentWorkouts(),
        BookingService.fetchMyBookings(),
      ]);
    } catch (_) {}

    final elapsed = stopwatch.elapsedMilliseconds;
    if (elapsed < 1400) {
      await Future.delayed(Duration(milliseconds: 1400 - elapsed));
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF08080A),
        body: SafeArea(
          child: Unit45LoadingWidget(
            subtitle: 'PREPARING YOUR WORKOUT & NUTRITION',
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFF7A4DF2),
          backgroundColor: const Color(0xFF08080A),
          onRefresh: () async {
            setState(() => _isLoading = true);
            await _loadData();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HomeHeader(
                  hasNotification: hasNotification,
                  userName: (!AuthService.isTrainer &&
                          !AuthService.displayName.contains('Georgia') &&
                          AuthService.displayName.isNotEmpty &&
                          AuthService.displayName != 'Member')
                      ? AuthService.displayName
                      : 'Anagh Sanil',
                  profileImage: mockUser.profileImage,
                ),
                const SizedBox(height: AppSpacing.xl),
                InbodySection(onNavigateToInbody: widget.onNavigateToInbody),
                const SizedBox(height: AppSpacing.xl),
                TodaysWorkoutSection(),
                const SizedBox(height: AppSpacing.xl),
                const TrainersAndBookingsBanner(),
                const SizedBox(height: AppSpacing.xl),
                NutritionOverviewSection(
                  onNavigateToNutrition: widget.onNavigateToNutrition,
                ),
                const SizedBox(height: AppSpacing.xl),
                const CommunitySpotlightCard(),
                const SizedBox(height: AppSpacing.xl),
                UpgradeProCard(),
                const SizedBox(height: 120),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
