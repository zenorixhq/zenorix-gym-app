import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/features/badges/presentation/widgets/achievement_celebration_modal.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _PendingCelebration {
  final String achievementKey;
  final String title;
  final String subtitle;
  final int xpReward;
  final IconData icon;
  final Color accentColor;
  final String tag;
  final bool showTrophyCabinetLink;
  final BuildContext? context;

  _PendingCelebration({
    required this.achievementKey,
    required this.title,
    required this.subtitle,
    required this.xpReward,
    required this.icon,
    required this.accentColor,
    required this.tag,
    required this.showTrophyCabinetLink,
    this.context,
  });
}

class AchievementNotificationService {
  static final Set<String> _celebratedKeys = {};
  static const String _prefKeyPrefix = 'u45_achieve_notif_';

  // Sequential celebration queue so concurrent achievements never trample each other
  static final List<_PendingCelebration> _queue = [];
  static bool _isDisplaying = false;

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

  /// Queues and displays celebration pop-ups sequentially without dropping any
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
    bool showTrophyCabinetLink = true,
  }) async {
    if (!force && hasCelebrated(achievementKey)) return;

    markCelebrated(achievementKey);

    _queue.add(_PendingCelebration(
      achievementKey: achievementKey,
      title: title,
      subtitle: subtitle,
      xpReward: xpReward,
      icon: icon,
      accentColor: accentColor,
      tag: tag,
      showTrophyCabinetLink: showTrophyCabinetLink,
      context: context,
    ));

    _processQueue();
  }

  /// Processes the queued celebrations one by one in FIFO order
  static Future<void> _processQueue() async {
    if (_isDisplaying || _queue.isEmpty) return;

    _isDisplaying = true;
    final item = _queue.removeAt(0);

    // Give any previous pop navigation a brief moment to finish its transition
    await Future.delayed(const Duration(milliseconds: 220));

    // Prefer root navigator context so celebration is always presented top-level above all sheets/pages
    BuildContext? activeContext = AppRoutes.rootNavigatorKey.currentContext;
    if (activeContext == null || !activeContext.mounted) {
      if (item.context != null && item.context!.mounted) {
        activeContext = item.context;
      }
    }

    if (activeContext == null || !activeContext.mounted) {
      debugPrint(
        'AchievementNotificationService: Waiting for mounted root context...',
      );
      await Future.delayed(const Duration(milliseconds: 200));
      activeContext = AppRoutes.rootNavigatorKey.currentContext;
      if (activeContext == null || !activeContext.mounted) {
        debugPrint(
          'AchievementNotificationService: No valid mounted context available, re-queuing.',
        );
        _queue.insert(0, item);
        _isDisplaying = false;
        return;
      }
    }

    final hasNext = _queue.isNotEmpty;
    final buttonText = hasNext ? 'Next Milestone →' : 'Awesome!';
    final displayTag =
        hasNext ? '${item.tag} • 1 of ${_queue.length + 1}' : item.tag;

    try {
      await AchievementCelebrationModal.show(
        context: activeContext,
        title: item.title,
        subtitle: item.subtitle,
        xpReward: item.xpReward,
        icon: item.icon,
        accentColor: item.accentColor,
        tag: displayTag,
        buttonText: buttonText,
        showTrophyCabinetLink: item.showTrophyCabinetLink,
      );
    } catch (e) {
      debugPrint('AchievementNotificationService presentation error: $e');
    } finally {
      _isDisplaying = false;
      // If there are more queued celebrations, trigger next modal with smooth pause
      if (_queue.isNotEmpty) {
        await Future.delayed(const Duration(milliseconds: 180));
        _processQueue();
      }
    }
  }

  /// 💧 Water Master Achievement (2,000ml)
  static Future<void> notifyWaterMaster(BuildContext context) {
    return notify(
      context: context,
      achievementKey: 'water_master',
      title: 'Water Master',
      subtitle:
          'You drank 2,000ml of water today! Hit your daily hydration milestone.',
      xpReward: 200,
      icon: Icons.water_drop_rounded,
      accentColor: const Color(0xFF06B6D4),
    );
  }

  /// 🥗 Daily Calorie Goal Completion Celebration (>= 2,050 Cal)
  static Future<void> notifyCalorieGoalCompleted(
    BuildContext context, {
    required int consumedCalories,
    required int targetCalories,
    bool force = false,
  }) {
    final today = DateTime.now().toLocal().toIso8601String().substring(0, 10);
    return notify(
      context: context,
      achievementKey: 'calorie_goal_completed_$today',
      title: 'Calorie Target Reached! 🎯',
      subtitle:
          'Incredible nutrition discipline! You logged $consumedCalories / $targetCalories Cal today.',
      xpReward: 300,
      icon: Icons.restaurant_rounded,
      accentColor: const Color(0xFF10B981),
      tag: 'NUTRITION GOAL COMPLETED',
      force: force,
    );
  }

  /// 🎯 Full Daily Hydration Goal Completed
  static Future<void> notifyDailyHydrationGoal(
    BuildContext context,
    int targetMl,
  ) {
    return notify(
      context: context,
      achievementKey: 'hydration_target_met',
      title: 'Hydration Champion',
      subtitle:
          'Congratulations! You reached your full daily target of ${targetMl}ml.',
      xpReward: 300,
      icon: Icons.local_drink_rounded,
      accentColor: const Color(0xFF38BDF8),
      tag: 'GOAL COMPLETED',
      force: true,
    );
  }

  /// 📊 InBody Pioneer Achievement Badge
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

  /// 📊 InBody Scan Logged Celebration (Always fires when user logs a machine scan)
  static Future<void> notifyInbodyScan(
    BuildContext context, {
    required double weight,
    required double bodyFat,
  }) {
    return notify(
      context: context,
      achievementKey: 'inbody_scan_${DateTime.now().millisecondsSinceEpoch}',
      title: 'InBody Scan Logged!',
      subtitle:
          'Recorded ${weight.toStringAsFixed(1)}kg • ${bodyFat.toStringAsFixed(1)}% Body Fat to your cloud timeline.',
      xpReward: 350,
      icon: Icons.monitor_weight_rounded,
      accentColor: const Color(0xFF3B82F6),
      tag: 'SCAN RECORDED',
      force: true,
    );
  }

  /// 🎯 Physique / Body Fat Goal Locked Celebration
  static Future<void> notifyGoalLocked(
    BuildContext context, {
    required double targetFat,
    required double targetWeight,
    required int weeks,
  }) {
    return notify(
      context: context,
      achievementKey: 'goal_locked_${DateTime.now().millisecondsSinceEpoch}',
      title: 'Physique Goal Locked!',
      subtitle:
          'Target: ${targetFat.toStringAsFixed(1)}% Body Fat & ${targetWeight.toStringAsFixed(1)}kg in $weeks weeks. Let\'s crush it!',
      xpReward: 250,
      icon: Icons.track_changes_rounded,
      accentColor: const Color(0xFF8B5CF6),
      tag: 'GOAL COMMITTED',
      force: true,
    );
  }

  /// 🔥 Body Fat Goal Hit Milestone
  static Future<void> notifyBodyFatGoal(
    BuildContext context, {
    required double targetFat,
    required double actualFat,
  }) {
    return notify(
      context: context,
      achievementKey:
          'body_fat_goal_${targetFat.toStringAsFixed(1)}_${DateTime.now().millisecondsSinceEpoch}',
      title: 'Body Fat Goal Hit!',
      subtitle:
          'Incredible discipline! Your body fat is ${actualFat.toStringAsFixed(1)}% (Target: ${targetFat.toStringAsFixed(1)}%).',
      xpReward: 500,
      icon: Icons.local_fire_department_rounded,
      accentColor: const Color(0xFFF97316),
      tag: 'GOAL COMPLETED',
      force: true,
    );
  }

  /// 🎯 Physique Goal Milestone
  static Future<void> notifyPhysiqueGoal(
    BuildContext context, {
    required String message,
  }) {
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
