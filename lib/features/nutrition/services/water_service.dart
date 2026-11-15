import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class WaterService {
  static final SupabaseClient _client = Supabase.instance.client;
  static const String _waterAmountKey = 'u45_today_water_ml';
  static const String _waterDateKey = 'u45_water_date';

  /// Reactive notifier for today's accumulated water intake in milliliters
  static final ValueNotifier<int> todayWaterMlNotifier = ValueNotifier<int>(1800);

  /// Reactive notifier for daily water goal in milliliters (Default: 4000ml = 4L)
  static final ValueNotifier<int> dailyTargetMlNotifier = ValueNotifier<int>(4000);

  static int get todayWaterMl => todayWaterMlNotifier.value;
  static int get dailyTargetMl => dailyTargetMlNotifier.value;

  static double get progressRatio {
    if (dailyTargetMlNotifier.value <= 0) return 0.0;
    return (todayWaterMlNotifier.value / dailyTargetMlNotifier.value).clamp(0.0, 1.0);
  }

  /// Initialize and load cached intake from SharedPreferences
  static Future<void> initialize() async {
    await _loadFromLocal();
    fetchTodayWater();
  }

  static Future<void> _loadFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dateStr = prefs.getString(_waterDateKey);
      if (dateStr != null) {
        final savedDate = DateTime.tryParse(dateStr);
        final now = DateTime.now();
        // Check if saved intake is from today
        if (savedDate != null &&
            savedDate.year == now.year &&
            savedDate.month == now.month &&
            savedDate.day == now.day) {
          final cachedAmount = prefs.getInt(_waterAmountKey);
          if (cachedAmount != null && cachedAmount > 0) {
            todayWaterMlNotifier.value = cachedAmount;
          }
        }
      }
    } catch (e) {
      debugPrint('WaterService._loadFromLocal error: $e');
    }
  }

  /// Fetches today's total water intake from Supabase cloud database
  static Future<int> fetchTodayWater() async {
    await _loadFromLocal();

    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        return todayWaterMlNotifier.value;
      }

      final now = DateTime.now().toUtc();
      final startOfDay = DateTime.utc(now.year, now.month, now.day).toIso8601String();

      final response = await _client
          .from('water_logs')
          .select('amount_ml')
          .eq('user_id', user.id)
          .gte('created_at', startOfDay);

      int total = 0;
      for (final row in (response as List)) {
        final amount = (row['amount_ml'] as num?)?.toInt() ?? 0;
        total += amount;
      }

      // If user has logged water today remotely, update and cache
      if (total > 0) {
        todayWaterMlNotifier.value = total;
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setInt(_waterAmountKey, total);
          await prefs.setString(_waterDateKey, DateTime.now().toIso8601String());
        } catch (_) {}
      }

      return todayWaterMlNotifier.value;
    } catch (e) {
      debugPrint('WaterService.fetchTodayWater remote notice (using local state): $e');
      return todayWaterMlNotifier.value;
    }
  }

  /// Adds water in milliliters (e.g. +250ml, +500ml, or custom)
  static Future<bool> addWater(int amountMl) async {
    if (amountMl <= 0) return false;

    // Immediately update reactive state for instant feedback
    todayWaterMlNotifier.value += amountMl;

    // Persist to local storage across page refreshes
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_waterAmountKey, todayWaterMlNotifier.value);
      await prefs.setString(_waterDateKey, DateTime.now().toIso8601String());
    } catch (e) {
      debugPrint('WaterService SharedPreferences save error: $e');
    }

    // Persist to Supabase
    try {
      final user = _client.auth.currentUser;
      if (user != null) {
        await _client.from('water_logs').insert({
          'user_id': user.id,
          'amount_ml': amountMl,
          'created_at': DateTime.now().toUtc().toIso8601String(),
        });
        debugPrint('WaterService: Successfully logged ${amountMl}ml to Supabase');
      }
      return true;
    } catch (e) {
      debugPrint('WaterService.addWater remote sync error (saved locally): $e');
      return true;
    }
  }

  /// Set a new daily target
  static void setDailyTarget(int targetMl) {
    if (targetMl > 0) {
      dailyTargetMlNotifier.value = targetMl;
    }
  }
}
