import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:fitnessapp/features/profile/services/user_profile_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  static final SupabaseClient _client = Supabase.instance.client;

  static User? get currentUser => _client.auth.currentUser;
  static Session? get currentSession => _client.auth.currentSession;
  static bool get isAuthenticated => currentSession != null;

  static Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  /// Returns the user's name from UserProfileService or Supabase metadata
  static String get displayName {
    final profileName = UserProfileService.currentProfile.fullName;
    if (profileName.trim().isNotEmpty) {
      return profileName.trim();
    }
    final user = currentUser;
    if (user == null) return isTrainer ? 'Coach Georgia Miller' : 'Anagh Sanil';
    final fullName = user.userMetadata?['full_name'] as String?;
    if (fullName != null && fullName.trim().isNotEmpty) {
      return fullName.trim();
    }
    return isTrainer ? 'Coach Georgia Miller' : 'Anagh Sanil';
  }

  /// Returns the user's email or fallback
  static String get displayEmail {
    final profileEmail = UserProfileService.currentProfile.email;
    if (profileEmail.trim().isNotEmpty) {
      return profileEmail.trim();
    }
    return currentUser?.email ?? (isTrainer ? 'georgia@unit45gym.com' : 'member@unit45.com');
  }

  /// Returns user's role: 'trainer' or 'client'
  static String get userRole {
    final profileRole = UserProfileService.currentProfile.role;
    if (profileRole.trim().isNotEmpty) {
      return profileRole.toLowerCase();
    }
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

  /// Sign Up with Email, Password, Role and profile metadata
  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    String role = 'client',
    String? phone,
    String? address,
    String? gymBranch,
    String? specialization,
    String? bio,
    String? avatarUrl,
  }) async {
    final data = <String, dynamic>{
      'full_name': fullName.trim(),
      'role': role.trim().toLowerCase(),
      'gym_branch': gymBranch ?? 'Unit45 Fitness Academy • Kochi',
    };
    if (phone != null && phone.trim().isNotEmpty) {
      data['phone'] = phone.trim();
    }
    if (address != null && address.trim().isNotEmpty) {
      data['address'] = address.trim();
    }
    if (specialization != null && specialization.trim().isNotEmpty) {
      data['specialization'] = specialization.trim();
    }
    if (bio != null && bio.trim().isNotEmpty) {
      data['bio'] = bio.trim();
    }
    if (avatarUrl != null && avatarUrl.trim().isNotEmpty) {
      data['avatar_url'] = avatarUrl.trim();
    }

    final response = await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: data,
    );

    if (response.user != null) {
      await UserProfileService.syncForUser(response.user!);
    } else {
      // Local immediate update for offline / simulated mode
      await UserProfileService.updateProfile(
        fullName: fullName.trim(),
        phone: phone,
        address: address,
        gymBranch: gymBranch ?? 'Unit45 Fitness Academy • Kochi',
        specialization: specialization,
        bio: bio,
      );
      UserProfileService.profileNotifier.value =
          UserProfileService.profileNotifier.value.copyWith(
        email: email.trim(),
        role: role.trim().toLowerCase(),
      );
      await UserProfileService.saveCurrentProfile();
    }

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

    if (response.user != null) {
      await UserProfileService.syncForUser(response.user!);
    } else {
      final isTrainer = email.toLowerCase().contains('coach') ||
          email.toLowerCase().endsWith('@unit45gym.com');
      await UserProfileService.resetToDefault(isTrainer: isTrainer);
    }

    return response;
  }

  /// Sign Out
  static Future<void> signOut() async {
    await _client.auth.signOut();
    await ProfileImageService.resetToDefault();
    await UserProfileService.resetToDefault(isTrainer: false);
  }
}
