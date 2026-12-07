import 'package:supabase_flutter/supabase_flutter.dart';

/// Scopes local SharedPreferences keys to the currently signed-in user ID
/// so multiple accounts on the same device never leak cached state.
class UserScope {
  static String? overrideUserIdForTest;

  static String get currentUserId {
    if (overrideUserIdForTest != null && overrideUserIdForTest!.isNotEmpty) {
      return overrideUserIdForTest!;
    }
    try {
      return Supabase.instance.client.auth.currentUser?.id ?? 'guest';
    } catch (_) {
      return 'guest';
    }
  }

  static String scopedKey(String baseKey) => '${currentUserId}_$baseKey';
}
