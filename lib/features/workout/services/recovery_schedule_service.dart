import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecoveryScheduleService {
  static const String _storageKey = 'u45_rest_days_set';

  /// Currently selected day on the weekly calendar
  static final ValueNotifier<DateTime> selectedDateNotifier =
      ValueNotifier<DateTime>(DateTime.now());

  /// Reactive set of dates (yyyy-MM-dd) marked as recovery/rest days
  static final ValueNotifier<Set<String>> restDatesNotifier =
      ValueNotifier<Set<String>>(_defaultRestDays);

  /// Pre-seeded Sunday rest day default
  static Set<String> get _defaultRestDays {
    final now = DateTime.now();
    final sunday = now.add(Duration(days: DateTime.sunday - now.weekday));
    return {_dateKey(sunday)};
  }

  static String _dateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Initialize and load saved rest days from local storage
  static Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_storageKey);
      if (saved != null) {
        restDatesNotifier.value = saved.toSet();
      }
    } catch (e) {
      debugPrint('RecoveryScheduleService.initialize error: $e');
    }
  }

  /// Check if a date is marked as a rest day
  static bool isRestDay(DateTime date) {
    return restDatesNotifier.value.contains(_dateKey(date));
  }

  /// Check if the currently selected date is a rest day
  static bool get isSelectedDateRestDay {
    return isRestDay(selectedDateNotifier.value);
  }

  /// Toggle rest day status for a specific date
  static Future<void> toggleRestDay(DateTime date) async {
    final key = _dateKey(date);
    final updated = Set<String>.from(restDatesNotifier.value);

    if (updated.contains(key)) {
      updated.remove(key);
    } else {
      updated.add(key);
    }

    restDatesNotifier.value = updated;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_storageKey, updated.toList());
    } catch (_) {}
  }
}
