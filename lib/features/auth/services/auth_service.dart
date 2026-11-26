import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  static final SupabaseClient _client = Supabase.instance.client;

  static User? get currentUser => _client.auth.currentUser;
  static Session? get currentSession => _client.auth.currentSession;
  static bool get isAuthenticated => currentSession != null;

  static Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  /// Returns the user's name or fallback
  static String get displayName {
    final user = currentUser;
    if (user == null) return isTrainer ? 'Coach Georgia Miller' : 'Anagh Sanil';
    if (isTrainer) {
      final fullName = user.userMetadata?['full_name'] as String?;
      if (fullName != null &&
          fullName.trim().isNotEmpty &&
          !fullName.toLowerCase().contains('anagh') &&
          fullName != 'Member') {
        return fullName.trim();
      }
      return 'Coach Georgia Miller';
    }
    final fullName = user.userMetadata?['full_name'] as String?;
    if (fullName != null &&
        fullName.trim().isNotEmpty &&
        !fullName.toLowerCase().contains('georgia') &&
        fullName != 'Member') {
      return fullName.trim();
    }
    return 'Anagh Sanil';
  }

  /// Returns the user's email or fallback
  static String get displayEmail {
    return currentUser?.email ?? 'member@unit45.com';
  }

  /// Returns user's role: 'trainer' or 'client'
  static String get userRole {
    final user = currentUser;
    if (user == null) return 'client';
    final role = user.userMetadata?['role'] as String?;
    if (role != null && role.isNotEmpty) return role.toLowerCase();
    if (user.email != null && user.email!.toLowerCase().endsWith('@unit45gym.com')) {
      return 'trainer';
    }
    return 'client';
  }

  static bool get isTrainer => userRole == 'trainer';

  /// Sign Up with Email, Password and metadata
  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    String? avatarUrl,
  }) async {
    final data = <String, dynamic>{
      'full_name': fullName.trim(),
    };
    if (avatarUrl != null && avatarUrl.trim().isNotEmpty) {
      data['avatar_url'] = avatarUrl.trim();
    }
    final response = await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: data,
    );
    return response;
  }

  /// Sign In with Email and Password
  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    return response;
  }

  /// Sign Out
  static Future<void> signOut() async {
    await _client.auth.signOut();
    await ProfileImageService.resetToDefault();
  }
}
