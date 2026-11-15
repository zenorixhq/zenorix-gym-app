import 'package:fitnessapp/features/badges/models/badge_item.dart';
import 'package:fitnessapp/features/inbody/services/inbody_service.dart';
import 'package:fitnessapp/features/membership/services/membership_service.dart';
import 'package:fitnessapp/features/nutrition/services/water_service.dart';
import 'package:flutter/material.dart';

class BadgesService {
  static final ValueNotifier<List<BadgeItem>> badgesNotifier =
      ValueNotifier<List<BadgeItem>>([]);

  /// Initialize and evaluate all user badges
  static void initialize() {
    refreshBadges();

    // Listen to reactive services to auto-unlock badges
    WaterService.todayWaterMlNotifier.addListener(refreshBadges);
    MembershipService.currentTierNotifier.addListener(refreshBadges);
    InbodyService.latestRecordNotifier.addListener(refreshBadges);
  }

  /// Recalculates badge unlock status and progress
  static void refreshBadges() {
    final waterMl = WaterService.todayWaterMl;
    final isWaterDone = waterMl >= 2000;
    final waterProgress = (waterMl / 2000.0).clamp(0.0, 1.0);

    final activeTier = MembershipService.currentTier;
    final isElite = activeTier.toLowerCase() == 'elite';

    final hasInbodyScan = InbodyService.scanHistoryNotifier.value.isNotEmpty;

    final list = [
      BadgeItem(
        id: 'first_workout',
        title: 'First Workout',
        category: 'Workout',
        description: 'Completed your inaugural workout session at Unit 45.',
        requirement: 'Log 1 completed workout',
        xp: 250,
        isUnlocked: true,
        progress: 1.0,
        progressLabel: '1 / 1 Completed',
        unlockedAt: DateTime.now().subtract(const Duration(days: 14)),
        icon: Icons.fitness_center_rounded,
        accentColor: const Color(0xFF7C3AED),
      ),
      BadgeItem(
        id: 'streak_7',
        title: '7-Day Streak',
        category: 'Consistency',
        description: 'Trained and logged nutrition or workouts 7 days in a row.',
        requirement: 'Maintain a 7-day gym streak',
        xp: 500,
        isUnlocked: true,
        progress: 1.0,
        progressLabel: '7 / 7 Days Active',
        unlockedAt: DateTime.now().subtract(const Duration(days: 2)),
        icon: Icons.local_fire_department_rounded,
        accentColor: const Color(0xFFF97316),
      ),
      BadgeItem(
        id: 'club_100kg',
        title: '100kg Club',
        category: 'Strength',
        description: 'Bench pressed, squatted, or deadlifted triple digits (100+ kg).',
        requirement: 'Log a personal lift of 100 kg or more',
        xp: 750,
        isUnlocked: false,
        progress: 0.65,
        progressLabel: '65 / 100 kg PR',
        icon: Icons.military_tech_rounded,
        accentColor: const Color(0xFFEAB308),
      ),
      BadgeItem(
        id: 'water_master',
        title: 'Water Master',
        category: 'Hydration',
        description: 'Hit your daily 2,000ml hydration target.',
        requirement: 'Drink 2,000ml water in a day',
        xp: 200,
        isUnlocked: isWaterDone,
        progress: waterProgress,
        progressLabel: isWaterDone
            ? '$waterMl / 2000 ml (Done!)'
            : '$waterMl / 2000 ml',
        unlockedAt: isWaterDone ? DateTime.now() : null,
        icon: Icons.water_drop_rounded,
        accentColor: const Color(0xFF06B6D4),
      ),
      BadgeItem(
        id: 'inbody_pioneer',
        title: 'InBody Pioneer',
        category: 'Composition',
        description: 'Completed full machine bioelectrical impedance scan.',
        requirement: 'Log 1 machine composition scan',
        xp: 350,
        isUnlocked: hasInbodyScan,
        progress: hasInbodyScan ? 1.0 : 0.0,
        progressLabel: hasInbodyScan ? '1 / 1 Scanned' : '0 / 1 Scans',
        unlockedAt: hasInbodyScan
            ? DateTime.now().subtract(const Duration(days: 5))
            : null,
        icon: Icons.monitor_weight_rounded,
        accentColor: const Color(0xFF3B82F6),
      ),
      BadgeItem(
        id: 'early_bird',
        title: 'Early Bird',
        category: 'Discipline',
        description: 'Clocked in for a workout session before 8:00 AM.',
        requirement: 'Complete a workout before 8:00 AM',
        xp: 300,
        isUnlocked: true,
        progress: 1.0,
        progressLabel: 'Session completed at 6:45 AM',
        unlockedAt: DateTime.now().subtract(const Duration(days: 7)),
        icon: Icons.wb_sunny_rounded,
        accentColor: const Color(0xFFF59E0B),
      ),
      BadgeItem(
        id: 'class_champion',
        title: 'Class Champion',
        category: 'Community',
        description: 'Attended 5 group fitness classes (HIIT, Boxing, Spin).',
        requirement: 'Book and attend 5 group classes',
        xp: 600,
        isUnlocked: false,
        progress: 0.6,
        progressLabel: '3 / 5 Classes Attended',
        icon: Icons.sports_kabaddi_rounded,
        accentColor: const Color(0xFFEC4899),
      ),
      BadgeItem(
        id: 'elite_tier',
        title: 'Elite VIP',
        category: 'Membership',
        description: 'Hold an active Unit 45 Elite all-access gym membership.',
        requirement: 'Subscribe to Elite Tier',
        xp: 1000,
        isUnlocked: isElite,
        progress: isElite ? 1.0 : 0.5,
        progressLabel: isElite ? 'Active Elite Member' : 'Tier: $activeTier',
        unlockedAt: isElite ? DateTime.now() : null,
        icon: Icons.workspace_premium_rounded,
        accentColor: const Color(0xFF8B5CF6),
      ),
    ];

    badgesNotifier.value = list;
  }

  /// Total XP earned from all unlocked badges
  static int get totalXp {
    return badgesNotifier.value
        .where((b) => b.isUnlocked)
        .fold(0, (sum, b) => sum + b.xp);
  }

  /// Total unlocked badges count
  static int get unlockedCount {
    return badgesNotifier.value.where((b) => b.isUnlocked).length;
  }

  /// Total badges count
  static int get totalCount => badgesNotifier.value.length;

  /// User level derived from XP
  static int get currentLevel => (totalXp / 500).floor() + 1;

  /// Rank title based on level
  static String get rankTitle {
    final level = currentLevel;
    if (level >= 6) return 'Legend of Iron';
    if (level >= 4) return 'Beast Mode';
    if (level >= 3) return 'Iron Warrior';
    if (level >= 2) return 'Fitness Enthusiast';
    return 'Rookie Lifter';
  }
}
