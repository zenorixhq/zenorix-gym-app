import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'gym_sync_platform_stub.dart'
    if (dart.library.html) 'gym_sync_platform_web.dart';

/// Cross-tab, cross-window, and inter-service synchronization coordinator.
/// Ensures changes made in Coach Studio (diet plans, assigned workouts, sessions)
/// reflect instantly in the Client view and vice-versa (PT/class bookings)
/// without requiring a manual page refresh.
class GymSyncService {
  static const String _syncTimestampKey = 'unit45_last_sync_timestamp';
  static int _localSyncTimestamp = 0;
  static bool _initialized = false;
  static Timer? _heartbeatTimer;

  static final List<Future<void> Function()> _syncHandlers = [];

  /// Register a callback to reload data when another tab/window commits changes
  static void registerHandler(Future<void> Function() handler) {
    if (!_syncHandlers.contains(handler)) {
      _syncHandlers.add(handler);
    }
  }

  /// Initialize real-time cross-tab listeners and fallback heartbeat
  static Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      _localSyncTimestamp = prefs.getInt(_syncTimestampKey) ?? 0;
    } catch (_) {}

    // 1. Browser BroadcastChannel / Storage listener (instant, <5ms)
    GymSyncPlatform.init((message) {
      _triggerReloads('cross_tab_event: $message');
    });

    // 2. Periodic heartbeat fallback (600ms) to guarantee sync even across backgrounded tabs
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(const Duration(milliseconds: 600), (_) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.reload();
        final remoteTimestamp = prefs.getInt(_syncTimestampKey) ?? 0;
        if (remoteTimestamp > _localSyncTimestamp) {
          _localSyncTimestamp = remoteTimestamp;
          _triggerReloads('heartbeat_sync ($remoteTimestamp)');
        }
      } catch (_) {}
    });
  }

  /// Notify all tabs, windows, and views that an update occurred
  static Future<void> broadcast(String reason) async {
    _localSyncTimestamp = DateTime.now().millisecondsSinceEpoch;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_syncTimestampKey, _localSyncTimestamp);
    } catch (_) {}

    // 1. Instantly trigger reloads in local isolate / session
    _triggerReloads('local_broadcast: $reason');

    // 2. Post to other browser tabs / windows
    GymSyncPlatform.postMessage(reason);
  }

  static void _triggerReloads(String source) {
    debugPrint('GymSyncService triggered: $source');
    for (final handler in _syncHandlers) {
      try {
        handler();
      } catch (e) {
        debugPrint('GymSyncService handler error: $e');
      }
    }
  }

  static void dispose() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    _initialized = false;
  }
}
