import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecoveryProtocolItem {
  final String id;
  final String title;
  final String duration;
  final String benefit;
  final String icon;
  final String category; // 'mobility', 'hydration', 'cardio', 'sleep'

  const RecoveryProtocolItem({
    required this.id,
    required this.title,
    required this.duration,
    required this.benefit,
    required this.icon,
    required this.category,
  });
}

class RecoveryScheduleService {
  static const String _storageKey = 'u45_rest_days_set';
  static const String _completedProtocolsKey = 'u45_completed_recovery_protocols';

  static final ValueNotifier<DateTime> selectedDateNotifier =
      ValueNotifier<DateTime>(DateTime.now());

  static final ValueNotifier<Set<String>> restDatesNotifier =
      ValueNotifier<Set<String>>(_defaultRestDays);

  static final ValueNotifier<Set<String>> completedProtocolsNotifier =
      ValueNotifier<Set<String>>({});

  /// Pre-seeded Sunday rest day and today default
  static Set<String> get _defaultRestDays {
    final now = DateTime.now();
    // Mark Sunday of current week as rest day by default
    final sunday = now.add(Duration(days: DateTime.sunday - now.weekday));
    return {_dateKey(sunday)};
  }

  static String _dateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Curated recovery protocols
  static const List<RecoveryProtocolItem> recoveryProtocols = [
    RecoveryProtocolItem(
      id: 'mobility',
      title: 'Full Body Mobility & Hamstring Stretch',
      duration: '15 mins',
      benefit: 'Relieves joint stiffness & improves hip/thoracic range of motion',
      icon: '🧘',
      category: 'mobility',
    ),
    RecoveryProtocolItem(
      id: 'hydration',
      title: 'Active Hydration & Magnesium Reload',
      duration: 'Target 2.5 L',
      benefit: 'Restores electrolyte balance & prevents muscle cramping',
      icon: '💧',
      category: 'hydration',
    ),
    RecoveryProtocolItem(
      id: 'walk',
      title: 'Low-Intensity Active Recovery Walk',
      duration: '20 mins · 85 kcal',
      benefit: 'Flushes lactic acid and increases parasympathetic tone',
      icon: '🚶',
      category: 'cardio',
    ),
    RecoveryProtocolItem(
      id: 'cryo',
      title: 'Contrast Shower / Cold Water Therapy',
      duration: '10 mins',
      benefit: 'Reduces delayed onset muscle soreness (DOMS)',
      icon: '🧊',
      category: 'mobility',
    ),
    RecoveryProtocolItem(
      id: 'sleep',
      title: 'Deep Non-REM Sleep Protocol',
      duration: '8+ Hours',
      benefit: 'Triggers human growth hormone release for tissue repair',
      icon: '💤',
      category: 'sleep',
    ),
  ];

  /// Initialize and load saved rest days
  static Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_storageKey);
      if (saved != null) {
        restDatesNotifier.value = saved.toSet();
      }

      final savedProtocols = prefs.getStringList(_completedProtocolsKey);
      if (savedProtocols != null) {
        completedProtocolsNotifier.value = savedProtocols.toSet();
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

  /// Toggle completion of a recovery activity protocol
  static Future<void> toggleProtocol(String protocolId) async {
    final updated = Set<String>.from(completedProtocolsNotifier.value);
    if (updated.contains(protocolId)) {
      updated.remove(protocolId);
    } else {
      updated.add(protocolId);
    }
    completedProtocolsNotifier.value = updated;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_completedProtocolsKey, updated.toList());
    } catch (_) {}
  }
}
