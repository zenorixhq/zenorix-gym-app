// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'package:flutter/foundation.dart';

class GymSyncPlatform {
  static html.BroadcastChannel? _channel;
  static bool _initialized = false;
  static final String _tabId =
      'tab_${DateTime.now().millisecondsSinceEpoch}_${DateTime.now().microsecondsSinceEpoch % 10000}';

  static html.BroadcastChannel get _getChannel =>
      _channel ??= html.BroadcastChannel('unit45_gym_sync');

  static void init(void Function(String) onMessage) {
    if (_initialized) return;
    _initialized = true;

    try {
      _getChannel.onMessage.listen((event) {
        final data = event.data;
        if (data != null) {
          onMessage(data.toString());
        }
      });
    } catch (e) {
      debugPrint('GymSyncPlatform BroadcastChannel init notice: $e');
    }

    try {
      html.window.onStorage.listen((event) {
        final key = event.key ?? '';
        final newValue = event.newValue ?? '';
        // Ignore events triggered by this tab itself
        if (newValue.startsWith('$_tabId:')) return;
        if (key.contains('unit45') || key.startsWith('flutter.')) {
          onMessage(key);
        }
      });
    } catch (e) {
      debugPrint('GymSyncPlatform onStorage init notice: $e');
    }
  }

  static void postMessage(String message) {
    try {
      _getChannel.postMessage(message);
    } catch (e) {
      debugPrint('GymSyncPlatform postMessage error: $e');
    }

    try {
      // Direct write to window.localStorage guarantees that every other browser
      // window/tab on this origin immediately receives an official StorageEvent!
      html.window.localStorage['unit45_sync_ping'] =
          '$_tabId:${DateTime.now().millisecondsSinceEpoch}_$message';
    } catch (e) {
      debugPrint('GymSyncPlatform postMessage localStorage error: $e');
    }
  }
}
