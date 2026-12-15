import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PushNotificationService {
  static bool _initialized = false;

  static const String _webVapidKey =
      'BHMapuQ6vcYY3XYLj_vM8tvtL5m4FiG9HzKNTqkAzOeKWAlqw4MncBmS1a9WMZf6StCRPOtm3rHnmUMj1zCPLv0';

  static Future<void> initialize() async {
    if (_initialized) return;
    try {
      if (kIsWeb) {
        await Firebase.initializeApp(
          options: const FirebaseOptions(
            apiKey: 'AIzaSyDeAGdzvMLC-pYRTPOtzej5gfTxxDzcZt0',
            appId: '1:917955954230:android:2ba21d4bb396a732affa97',
            messagingSenderId: '917955954230',
            projectId: 'unit45-gym-app',
          ),
        );
      } else {
        await Firebase.initializeApp();
      }
      _initialized = true;

      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      final token = kIsWeb
          ? await messaging.getToken(vapidKey: _webVapidKey)
          : await messaging.getToken();
      if (token != null) {
        await _saveTokenToSupabase(token);
      }
      messaging.onTokenRefresh.listen(_saveTokenToSupabase);
    } catch (e) {
      debugPrint('PushNotificationService.initialize notice: $e');
    }
  }

  static Future<void> syncTokenForCurrentUser() async {
    try {
      if (!_initialized) {
        await initialize();
      }
      final token = kIsWeb
          ? await FirebaseMessaging.instance.getToken(vapidKey: _webVapidKey)
          : await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await _saveTokenToSupabase(token);
      }
    } catch (_) {}
  }

  static Future<void> _saveTokenToSupabase(String token) async {
    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (user == null) return;
      final platform = kIsWeb
          ? 'web'
          : (defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android');
      await client.from('device_push_tokens').upsert(
        {
          'user_id': user.id,
          'fcm_token': token,
          'platform': platform,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        },
        onConflict: 'user_id,fcm_token',
      );
    } catch (e) {
      debugPrint('PushNotificationService._saveTokenToSupabase notice: $e');
    }
  }

  /// Sends a push notification via the `send-push-notification` Supabase Edge Function.
  static Future<bool> sendPush({
    required String title,
    required String body,
    String target = 'all',
    String? targetValue,
    Map<String, dynamic>? data,
  }) async {
    try {
      final res = await Supabase.instance.client.functions.invoke(
        'send-push-notification',
        body: {
          'title': title,
          'body': body,
          'target': target,
          if (targetValue != null) 'targetValue': targetValue,
          if (data != null) 'data': data,
        },
      );
      return res.data is Map && res.data['ok'] == true;
    } catch (e) {
      debugPrint('PushNotificationService.sendPush notice: $e');
      return false;
    }
  }
}
