import 'package:fitnessapp/features/badges/presentation/widgets/achievement_celebration_modal.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AchievementNotificationService {
  static final Set<String> _celebratedKeys = {};
  static const String _prefKeyPrefix = 'u45_achieve_notif_';

  /// Check if an achievement was already celebrated
  static bool hasCelebrated(String key) => _celebratedKeys.contains(key);

  /// Mark an achievement as celebrated
  static void markCelebrated(String key) {
    _celebratedKeys.add(key);
    SharedPreferences.getInstance().then((prefs) {
      prefs.setBool('$_prefKeyPrefix$key', true);
    }).catchError((_) {});
  }

  /// Initialize cached celebration history
  static Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final key in prefs.getKeys()) {
        if (key.startsWith(_prefKeyPrefix)) {
          _celebratedKeys.add(key.replaceFirst(_prefKeyPrefix, ''));
        }
      }
    } catch (_) {}
  }

  /// Shows the celebration pop-up if not already celebrated in this session
  static Future<void> notify({
    required BuildContext context,
    required String achievementKey,
    required String title,
    required String subtitle,
    required int xpReward,
    required IconData icon,
    Color accentColor = const Color(0xFF7C3AED),
    String tag = 'ACHIEVEMENT UNLOCKED',
    bool force = false,
  }) async {
    if (!force && hasCelebrated(achievementKey)) return;

    markCelebrated(achievementKey);

    if (!context.mounted) return;

    await AchievementCelebrationModal.show(
      context: context,
      title: title,
      subtitle: subtitle,
      xpReward: xpReward,
      icon: icon,
      accentColor: accentColor,
      tag: tag,
    );
  }

  /// 💧 Water Master Achievement (2,000ml)
  static Future<void> notifyWaterMaster(BuildContext context) {
    return notify(
      context: context,
      achievementKey: 'water_master',
      title: 'Water Master',
      subtitle: 'You drank 2,000ml of water today! Hit your daily hydration milestone.',
      xpReward: 200,
      icon: Icons.water_drop_rounded,
      accentColor: const Color(0xFF06B6D4),
    );
  }

  /// 🎯 Full Daily Hydration Goal Completed
  static Future<void> notifyDailyHydrationGoal(BuildContext context, int targetMl) {
    return notify(
      context: context,
      achievementKey: 'hydration_target_met',
      title: 'Hydration Champion',
      subtitle: 'Congratulations! You reached your full daily target of ${targetMl}ml.',
      xpReward: 300,
      icon: Icons.local_drink_rounded,
      accentColor: const Color(0xFF38BDF8),
      tag: 'GOAL COMPLETED',
      force: true,
    );
  }

  /// 📊 InBody Pioneer Achievement
  static Future<void> notifyInbodyPioneer(BuildContext context) {
    return notify(
      context: context,
      achievementKey: 'inbody_pioneer',
      title: 'InBody Pioneer',
      subtitle: 'Machine body composition scan recorded to the cloud!',
      xpReward: 350,
      icon: Icons.monitor_weight_rounded,
      accentColor: const Color(0xFF3B82F6),
    );
  }

  /// 🎯 Physique Goal Milestone
  static Future<void> notifyPhysiqueGoal(BuildContext context, {required String message}) {
    return notify(
      context: context,
      achievementKey: 'physique_goal_milestone',
      title: 'Physique Milestone',
      subtitle: message,
      xpReward: 400,
      icon: Icons.track_changes_rounded,
      accentColor: const Color(0xFF8B5CF6),
      tag: 'GOAL ACHIEVED',
      force: true,
    );
  }

  /// 🏋️ First Workout Session Achievement
  static Future<void> notifyFirstWorkout(BuildContext context) {
    return notify(
      context: context,
      achievementKey: 'first_workout',
      title: 'First Workout',
      subtitle: 'You completed your workout session! Progress saved to the cloud.',
      xpReward: 250,
      icon: Icons.fitness_center_rounded,
      accentColor: const Color(0xFF7C3AED),
    );
  }

  /// ⭐ Elite VIP Membership Achievement
  static Future<void> notifyEliteTier(BuildContext context) {
    return notify(
      context: context,
      achievementKey: 'elite_tier',
      title: 'Elite VIP',
      subtitle: 'Welcome to Elite VIP All-Access! Premium perks unlocked.',
      xpReward: 1000,
      icon: Icons.workspace_premium_rounded,
      accentColor: const Color(0xFF8B5CF6),
    );
  }
}
