import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'gym_sync_platform_stub.dart'
    if (dart.library.html) 'gym_sync_platform_web.dart';

typedef StateExporter = Map<String, dynamic> Function();
typedef StateImporter = Future<void> Function(dynamic data);

/// Cross-tab, cross-window, and multi-device cloud synchronization coordinator.
/// Uses Supabase Realtime WebSockets to synchronize changes in real-time
/// across any number of physical devices (Trainer phone, Client phone, Web browser)
/// without requiring a manual page refresh.
class GymSyncService {
  static const String _syncTimestampKey = 'unit45_last_sync_timestamp';
  static const String _deviceIdKey = 'unit45_sync_device_id';
  static const String _cloudChannelName = 'unit45_gym_cloud_sync';
  static const String _cloudEventName = 'gym_sync';

  static int _localSyncTimestamp = 0;
  static String _deviceId = '';
  static bool _initialized = false;
  static bool _isCloudSubscribed = false;
  static bool _pendingBroadcast = false;
  static Timer? _heartbeatTimer;
  static RealtimeChannel? _cloudChannel;

  static final List<Future<void> Function()> _syncHandlers = [];
  static final Map<String, StateExporter> _stateExporters = {};
  static final Map<String, StateImporter> _stateImporters = {};

  /// Current unique device ID
  static String get deviceId => _deviceId;

  /// Register a module exporter and importer for cloud synchronization
  static void registerModule({
    required String key,
    required StateExporter exporter,
    required StateImporter importer,
  }) {
    _stateExporters[key] = exporter;
    _stateImporters[key] = importer;
  }

  /// Register a callback to reload data when another tab/window/device commits changes
  static void registerHandler(Future<void> Function() handler) {
    if (!_syncHandlers.contains(handler)) {
      _syncHandlers.add(handler);
    }
  }

  /// Initialize real-time cross-device cloud sync and fallback local heartbeat
  static Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      _localSyncTimestamp = prefs.getInt(_syncTimestampKey) ?? 0;

      var storedId = prefs.getString(_deviceIdKey);
      if (storedId == null || storedId.isEmpty) {
        storedId =
            'dev_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(999999)}';
        await prefs.setString(_deviceIdKey, storedId);
      }
      _deviceId = storedId;
    } catch (_) {
      if (_deviceId.isEmpty) {
        _deviceId =
            'dev_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(999999)}';
      }
    }

    // 1. Browser BroadcastChannel / Storage listener (instant cross-tab on same browser)
    GymSyncPlatform.init((message) {
      _triggerReloads('cross_tab_event: $message');
    });

    // 2. Periodic heartbeat fallback (600ms) for backgrounded browser tabs on same machine
    _heartbeatTimer?.cancel();
    _heartbeatTimer =
        Timer.periodic(const Duration(milliseconds: 600), (_) async {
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

    // 3. Connect to Supabase Realtime Cloud WebSocket for physical multi-device sync
    _initCloudChannel();
  }

  static void _initCloudChannel() {
    try {
      final client = Supabase.instance.client;
      _cloudChannel = client.channel(
        _cloudChannelName,
        opts: const RealtimeChannelConfig(self: false),
      );

      _cloudChannel!.onBroadcast(
        event: _cloudEventName,
        callback: (payload) async {
          await _handleIncomingCloudPayload(payload);
        },
      ).subscribe((status, [error]) async {
        debugPrint(
            'GymSyncService: Cloud Channel status: $status (error: $error)');
        if (status == RealtimeSubscribeStatus.subscribed) {
          _isCloudSubscribed = true;
          // Connected to cloud cluster! Request latest state in case peer device made changes
          await _requestCatchupFromPeers();
          if (_pendingBroadcast) {
            _pendingBroadcast = false;
            await _broadcastFullCloudState(reason: 'queued_subscription_broadcast');
          }
        } else if (status == RealtimeSubscribeStatus.closed || status == RealtimeSubscribeStatus.channelError) {
          _isCloudSubscribed = false;
        }
      });
    } catch (e) {
      debugPrint('GymSyncService: Error initializing cloud channel: $e');
    }
  }

  static Future<void> _handleIncomingCloudPayload(
      Map<String, dynamic> payload) async {
    try {
      final senderId = payload['sender_id'] as String?;
      if (senderId != null && senderId == _deviceId) {
        return; // Ignore own broadcasts
      }

      final type = payload['type'] as String?;
      if (type == 'catchup_request') {
        // Another physical device joined and requested current state
        debugPrint(
            'GymSyncService: Responding to catchup request from peer ($senderId)');
        await _broadcastFullCloudState(reason: 'catchup_response');
        return;
      }

      final reason = payload['reason'] as String? ?? 'cloud_update';
      final remoteTs = (payload['timestamp'] as num?)?.toInt() ?? 0;
      if (remoteTs > _localSyncTimestamp) {
        _localSyncTimestamp = remoteTs;
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setInt(_syncTimestampKey, _localSyncTimestamp);
        } catch (_) {}
      }

      // Import modules payload
      final modules = payload['modules'];
      if (modules is Map) {
        for (final entry in _stateImporters.entries) {
          if (modules.containsKey(entry.key)) {
            try {
              await entry.value(modules[entry.key]);
            } catch (e) {
              debugPrint(
                  'GymSyncService: Error importing module ${entry.key}: $e');
            }
          }
        }
      }

      _triggerReloads('cloud_realtime: $reason');
    } catch (e) {
      debugPrint('GymSyncService: Error handling incoming cloud payload: $e');
    }
  }

  static Future<void> _requestCatchupFromPeers() async {
    if (_cloudChannel == null || !_isCloudSubscribed) return;
    try {
      await _cloudChannel!.sendBroadcastMessage(
        event: _cloudEventName,
        payload: {
          'type': 'catchup_request',
          'sender_id': _deviceId,
          'timestamp': _localSyncTimestamp,
        },
      );
      debugPrint('GymSyncService: Sent catchup request to cloud peers');
    } catch (e) {
      debugPrint('GymSyncService: Catchup request error: $e');
    }
  }

  /// Notify all tabs, windows, and physical devices that an update occurred
  static Future<void> broadcast(String reason) async {
    _localSyncTimestamp = DateTime.now().millisecondsSinceEpoch;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_syncTimestampKey, _localSyncTimestamp);
    } catch (_) {}

    // 1. Instantly trigger reloads in local isolate / session
    _triggerReloads('local_broadcast: $reason');

    // 2. Post to other browser tabs / windows on this device
    GymSyncPlatform.postMessage(reason);

    // 3. Broadcast to all physical devices over Supabase Realtime WebSocket
    await _broadcastFullCloudState(reason: reason);
  }

  static const Map<String, List<String>> _targetedReasonModules = {
    'coach_studio_state_updated': ['coach_studio'],
    'upcoming_workout_added': ['coach_studio'],
    'client_booking_created': ['bookings', 'coach_studio'],
    'client_booking_cancelled': ['bookings', 'coach_studio'],
    'session_completed': ['bookings', 'coach_studio'],
    'gym_class_posted': ['gym_classes', 'coach_studio', 'bookings'],
    'community_post_created': ['community'],
    'community_like_toggled': ['community'],
    'community_comment_added': ['community'],
    'trainer_chat_message': ['trainer_chat'],
    'inbody_goals_updated': ['inbody_goals'],
    'profile_avatars_updated': ['profile_avatars'],
  };

  static Future<void> _broadcastFullCloudState({required String reason}) async {
    if (_cloudChannel == null) return;
    if (!_isCloudSubscribed) {
      _pendingBroadcast = true;
      debugPrint('GymSyncService: Cloud channel not yet subscribed, queuing broadcast ($reason)');
      return;
    }
    try {
      final targetKeys = _targetedReasonModules[reason];
      if (targetKeys == null) {
        // Send each module individually on catchup/full sync so no single
        // WebSocket frame exceeds Supabase Realtime's broadcast size limit.
        for (final entry in _stateExporters.entries) {
          try {
            final moduleData = entry.value();
            if (moduleData.isEmpty) continue;
            await _cloudChannel!.sendBroadcastMessage(
              event: _cloudEventName,
              payload: {
                'type': 'sync_update',
                'sender_id': _deviceId,
                'reason': '${reason}_${entry.key}',
                'timestamp': _localSyncTimestamp,
                'modules': {entry.key: moduleData},
              },
            );
          } catch (e) {
            debugPrint('GymSyncService: Error broadcasting module ${entry.key}: $e');
          }
        }
        return;
      }

      final exportedModules = <String, dynamic>{};
      for (final entry in _stateExporters.entries) {
        if (!targetKeys.contains(entry.key)) continue;
        try {
          exportedModules[entry.key] = entry.value();
        } catch (e) {
          debugPrint('GymSyncService: Error exporting module ${entry.key}: $e');
        }
      }

      final payload = {
        'type': 'sync_update',
        'sender_id': _deviceId,
        'reason': reason,
        'timestamp': _localSyncTimestamp,
        'modules': exportedModules,
      };

      await _cloudChannel!.sendBroadcastMessage(
        event: _cloudEventName,
        payload: payload,
      );
      debugPrint(
          'GymSyncService: Broadcasted cloud state ($reason) with ${exportedModules.keys.toList()}');
    } catch (e) {
      debugPrint('GymSyncService: Cloud broadcast error: $e');
    }
  }

  static bool _isReloading = false;
  static DateTime _lastReloadTime = DateTime.fromMillisecondsSinceEpoch(0);

  static void _triggerReloads(String source) {
    if (_isReloading) {
      debugPrint('GymSyncService: Suppressed recursive reload trigger ($source)');
      return;
    }
    final now = DateTime.now();
    if (now.difference(_lastReloadTime).inMilliseconds < 100) {
      debugPrint('GymSyncService: Throttled reload trigger ($source)');
      return;
    }
    _lastReloadTime = now;
    _isReloading = true;
    try {
      debugPrint('GymSyncService triggered: $source');
      for (final handler in _syncHandlers) {
        try {
          handler();
        } catch (e) {
          debugPrint('GymSyncService handler error: $e');
        }
      }
    } finally {
      _isReloading = false;
    }
  }

  static void dispose() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    _cloudChannel?.unsubscribe();
    _cloudChannel = null;
    _initialized = false;
  }
}
