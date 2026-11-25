// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

class GymSyncPlatform {
  static html.BroadcastChannel? _channel;

  static void init(void Function(String) onMessage) {
    try {
      _channel = html.BroadcastChannel('unit45_gym_sync');
      _channel?.onMessage.listen((event) {
        if (event.data != null) {
          onMessage(event.data.toString());
        }
      });
      html.window.onStorage.listen((event) {
        if (event.key != null && event.key!.startsWith('unit45_')) {
          onMessage(event.key!);
        }
      });
    } catch (_) {}
  }

  static void postMessage(String message) {
    try {
      _channel?.postMessage(message);
    } catch (_) {}
  }
}
