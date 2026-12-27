import 'package:fitnessapp/features/admin/services/admin_service.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:fitnessapp/features/profile/services/user_profile_service.dart';
import 'package:fitnessapp/core/services/push_notification_service.dart';
import 'package:fitnessapp/features/nutrition/services/nutrition_service.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/workout/services/workout_service.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  static SupabaseClient get _client => Supabase.instance.client;
  static bool _localAdminAuthenticated = false;

  static User? get currentUser {
    try {
      return _client.auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  static Session? get currentSession {
    try {
      return _client.auth.currentSession;
    } catch (_) {
      return null;
    }
  }

  static bool get isAuthenticated => currentSession != null || _localAdminAuthenticated;

  static String _dbRoleForProfile(String rawRole) {
    final lower = rawRole.trim().toLowerCase();
    if (lower == 'trainer' || lower == 'coach') return 'trainer';
    if (lower == 'admin') return 'admin';
    if (lower == 'super_admin') return 'super_admin';
    return 'member';
  }

  static Future<void> _upsertProfileRow(
    User user, {
    String? fullName,
    String? phone,
    String? role,
    String? gymBranch,
    String? avatarUrl,
  }) async {
    try {
      final meta = user.userMetadata ?? {};
      final resolvedRole = _dbRoleForProfile(
        role ?? meta['role']?.toString() ?? UserProfileService.currentProfile.role,
      );
      final resolvedAvatar = avatarUrl ?? meta['avatar_url']?.toString() ?? '';
      await _client.from('profiles').upsert({
        'id': user.id,
        'full_name': (fullName ?? meta['full_name']?.toString() ?? UserProfileService.currentProfile.fullName).trim(),
        'email': (user.email ?? '').trim(),
        'phone': (phone ?? user.phone ?? meta['phone']?.toString() ?? UserProfileService.currentProfile.phone).trim(),
        'role': resolvedRole,
        'gym_branch': (gymBranch ?? meta['gym_branch']?.toString() ?? UserProfileService.currentProfile.gymBranch).trim(),
        'avatar_url': ProfileImageService.isStockAvatarUrl(resolvedAvatar) ? '' : resolvedAvatar,
      });
    } catch (e) {
      debugPrint('AuthService._upsertProfileRow error: $e');
    }
  }

  static Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  /// Returns the user's name from UserProfileService or Supabase metadata
  static String get displayName {
    final profileName = UserProfileService.currentProfile.fullName;
    if (profileName.trim().isNotEmpty) {
      return profileName.trim();
    }
    if (isAdmin) return 'Unit 45 Admin';
    final user = currentUser;
    if (user == null) return isTrainer ? 'Coach' : 'Member';
    final fullName = user.userMetadata?['full_name'] as String?;
    if (fullName != null && fullName.trim().isNotEmpty) {
      return fullName.trim();
    }
    return isTrainer ? 'Coach' : 'Member';
  }

  /// Returns the user's email or fallback
  static String get displayEmail {
    final profileEmail = UserProfileService.currentProfile.email;
    if (profileEmail.trim().isNotEmpty) {
      return profileEmail.trim();
    }
    return currentUser?.email ??
        (isAdmin
            ? 'admin@unit45gym.com'
            : '');
  }

  /// Returns user's role: 'admin', 'trainer' or 'client'
  static String get userRole {
    if (_localAdminAuthenticated) return 'admin';
    final profileRole = UserProfileService.currentProfile.role;
    if (profileRole.trim().isNotEmpty) {
      return profileRole.toLowerCase();
    }
    final user = currentUser;
    if (user == null) return 'client';
    final role = user.userMetadata?['role'] as String?;
    if (role != null && role.isNotEmpty) return role.toLowerCase();
    final emailLower = (user.email ?? '').toLowerCase();
    if (emailLower.startsWith('admin@')) {
      return 'admin';
    }
    // Check if this email was pre-registered as a trainer by Admin
    if (AdminService.isInvitedTrainerEmail(emailLower)) {
      return 'trainer';
    }
    if (emailLower.endsWith('@unit45gym.com')) {
      return 'trainer';
    }
    return 'client';
  }

  static bool get isTrainer => userRole == 'trainer';
  static bool get isAdmin => userRole == 'admin';

  /// Sign Up with Email, Password, Role and profile metadata.
  /// Role is auto-detected: if the email was pre-registered by Admin as a
  /// trainer invite, the role is overridden to 'trainer' regardless of what
  /// the caller passes.
  /// Checks Supabase (`invited_coaches` + `profiles`) to see if [email] is an
  /// admin-invited coach, falling back to local `AdminService`.
  static Future<bool> checkIsInvitedCoach(String email) async {
    final clean = email.trim().toLowerCase();
    if (clean.isEmpty) return false;
    if (AdminService.isInvitedTrainerEmail(clean)) return true;
    try {
      final res = await _client.rpc(
        'is_invited_coach',
        params: {'check_email': clean},
      );
      return res == true;
    } catch (_) {
      return false;
    }
  }

  /// Resolves an email address from a 10-digit phone number for phone+password login.
  static Future<String?> resolveEmailForPhoneLogin(String phoneInput) async {
    final digits = phoneInput.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) return null;
    try {
      final res = await _client.rpc(
        'resolve_login_email_by_phone',
        params: {'phone_input': phoneInput.trim()},
      );
      final email = res?.toString().trim() ?? '';
      return email.isEmpty ? null : email;
    } catch (_) {
      return null;
    }
  }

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
    // Auto-detect trainer role from admin-invited emails (cloud + local)
    final isInvitedCoach = await checkIsInvitedCoach(email);
    final effectiveRole = isInvitedCoach
        ? 'trainer'
        : role.trim().toLowerCase();

    final dbRole = _dbRoleForProfile(effectiveRole);
    final cleanAvatar = (avatarUrl != null &&
            !ProfileImageService.isStockAvatarUrl(avatarUrl))
        ? avatarUrl.trim()
        : '';

    final data = <String, dynamic>{
      'full_name': fullName.trim(),
      'role': dbRole,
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
    if (cleanAvatar.isNotEmpty) {
      data['avatar_url'] = cleanAvatar;
    }

    final response = await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: data,
    );

    if (response.user != null &&
        response.user!.identities != null &&
        response.user!.identities!.isEmpty) {
      throw const AuthException(
        'An account with this email already exists. Please sign in instead.',
        code: 'user_already_exists',
      );
    }

    if (response.user != null) {
      await UserProfileService.syncForUser(response.user!);
      await _upsertProfileRow(
        response.user!,
        fullName: fullName.trim(),
        phone: phone?.trim() ?? '',
        role: dbRole,
        gymBranch: gymBranch ?? 'Unit45 Fitness Academy • Kochi',
        avatarUrl: cleanAvatar,
      );
      await CoachStudioService.syncForCurrentUser(user: response.user);
      PushNotificationService.syncTokenForCurrentUser().catchError((_) {});
      if (isAdmin) {
        await AdminService.syncFromSupabase();
      }
    }

    return response;
  }

  /// Sign In with Email and Password
  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim();
    final lowerEmail = cleanEmail.toLowerCase();

    if (lowerEmail.startsWith('admin@')) {
      final response = await _client.auth
          .signInWithPassword(email: cleanEmail, password: password)
          .timeout(const Duration(seconds: 8));
      _localAdminAuthenticated = true;
      await UserProfileService.resetToAdmin();
      await AdminService.syncFromSupabase();
      return response;
    }

    _localAdminAuthenticated = false;
    final response = await _client.auth.signInWithPassword(
      email: cleanEmail,
      password: password,
    );

    if (response.user != null) {
      final profileRow = await _client
          .from('profiles')
          .select()
          .eq('id', response.user!.id)
          .maybeSingle();

      if (profileRow == null) {
        _localAdminAuthenticated = false;
        try {
          await _client.auth.signOut().timeout(const Duration(seconds: 2));
        } catch (_) {}
        await UserProfileService.resetToDefault(isTrainer: false);
        throw const AuthException(
          'Account not found in database. Please sign up first.',
        );
      }

      await UserProfileService.syncForUser(
        response.user!,
        profileRow: profileRow,
      );
      await CoachStudioService.syncForCurrentUser(user: response.user);
      NutritionService.syncForCurrentUser().catchError((_) {});
      PushNotificationService.syncTokenForCurrentUser().catchError((_) {});
      if (isAdmin) {
        await AdminService.syncFromSupabase();
      }
    } else {
      final isTrainerEmail = AdminService.isInvitedTrainerEmail(lowerEmail) ||
          lowerEmail.contains('coach') ||
          lowerEmail.endsWith('@unit45gym.com');
      await UserProfileService.resetToDefault(isTrainer: isTrainerEmail);
    }

    return response;
  }

  /// Checks if a member profile already exists for the given phone number.
  /// Returns a masked email hint if found, or null if no conflict exists.
  static Future<String?> findExistingAccountByPhone(String phone) async {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 7) return null;
    final tail = digits.length > 10
        ? digits.substring(digits.length - 10)
        : digits;
    try {
      final rows = await _client
          .from('profiles')
          .select('email')
          .ilike('phone', '%$tail')
          .limit(1);
      if (rows.isEmpty) return null;
      final email = rows.first['email']?.toString() ?? '';
      if (email.contains('@')) {
        final parts = email.split('@');
        final local = parts.first;
        final masked = local.length <= 2
            ? '${local[0]}***'
            : '${local.substring(0, 2)}***';
        return '$masked@${parts.last}';
      }
      return 'your existing account';
    } catch (_) {
      return null;
    }
  }

  /// Send password reset email / 6-digit recovery code
  static Future<void> resetPassword(String email) async {
    await _client.auth.resetPasswordForEmail(
      email.trim(),
      redirectTo: kIsWeb
          ? 'https://zenorixhq.github.io/zenorix-gym-app/'
          : 'io.supabase.unit45://login-callback',
    );
  }

  /// Verify 6-digit recovery OTP and update password in-app
  static Future<void> verifyRecoveryOtpAndSetPassword({
    required String email,
    required String token,
    required String newPassword,
  }) async {
    await _client.auth.verifyOTP(
      email: email.trim(),
      token: token.trim(),
      type: OtpType.recovery,
    );
    await _client.auth.updateUser(UserAttributes(password: newPassword));
  }

  /// Sign in with Google OAuth
  static Future<bool> signInWithGoogle() async {
    return _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: kIsWeb ? null : 'io.supabase.unit45://login-callback',
    );
  }

  /// Sign in with Apple OAuth (iOS)
  static Future<bool> signInWithApple() async {
    return _client.auth.signInWithOAuth(
      OAuthProvider.apple,
      redirectTo: kIsWeb ? null : 'io.supabase.unit45://login-callback',
    );
  }

  /// Send SMS OTP for phone sign-in
  static Future<void> sendPhoneOtp(String phone) async {
    await _client.auth.signInWithOtp(phone: phone.trim());
  }

  /// Verify SMS OTP for phone sign-in
  static Future<AuthResponse> verifyPhoneOtp({
    required String phone,
    required String token,
  }) async {
    return _client.auth.verifyOTP(
      phone: phone.trim(),
      token: token.trim(),
      type: OtpType.sms,
    );
  }

  /// Sign Out
  static Future<void> signOut() async {
    _localAdminAuthenticated = false;
    await CoachStudioService.clearForSignOut();
    await WorkoutService.clearForSignOut();
    await NutritionService.clearForSignOut();
    try {
      await _client.auth.signOut().timeout(const Duration(seconds: 2));
    } catch (_) {}
    await ProfileImageService.resetToDefault();
    await UserProfileService.resetToDefault(isTrainer: false);
  }
}
