import 'dart:convert';
import 'package:fitnessapp/core/constants/gym_branches.dart';
import 'package:fitnessapp/features/admin/services/admin_service.dart';
import 'package:fitnessapp/features/membership/services/membership_service.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserProfile {
  final String fullName;
  final String email;
  final String phone;
  final String address;
  final String gymBranch;
  final String role; // 'client' or 'trainer'
  final String? emergencyContact;
  final String? fitnessGoal;
  final String? specialization;
  final String? bio;
  final String? height;
  final String? weight;

  const UserProfile({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.address,
    required this.gymBranch,
    required this.role,
    this.emergencyContact,
    this.fitnessGoal,
    this.specialization,
    this.bio,
    this.height,
    this.weight,
  });

  bool get isTrainer => role.toLowerCase() == 'trainer';
  bool get isAdmin => role.toLowerCase() == 'admin';

  UserProfile copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? address,
    String? gymBranch,
    String? role,
    String? emergencyContact,
    String? fitnessGoal,
    String? specialization,
    String? bio,
    String? height,
    String? weight,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      gymBranch: gymBranch ?? this.gymBranch,
      role: role ?? this.role,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      fitnessGoal: fitnessGoal ?? this.fitnessGoal,
      specialization: specialization ?? this.specialization,
      bio: bio ?? this.bio,
      height: height ?? this.height,
      weight: weight ?? this.weight,
    );
  }

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'address': address,
        'gymBranch': gymBranch,
        'role': role,
        'emergencyContact': emergencyContact,
        'fitnessGoal': fitnessGoal,
        'specialization': specialization,
        'bio': bio,
        'height': height,
        'weight': weight,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        fullName: json['fullName'] as String? ?? 'Anagh Sanil',
        email: json['email'] as String? ?? 'member@unit45.com',
        phone: json['phone'] as String? ?? '+91 98765 43210',
        address: json['address'] as String? ?? 'Marine Drive, Kochi, Kerala 682031',
        gymBranch: json['gymBranch'] as String? ?? GymBranches.vyttila,
        role: json['role'] as String? ?? 'client',
        emergencyContact: json['emergencyContact'] as String?,
        fitnessGoal: json['fitnessGoal'] as String? ?? 'Hypertrophy & Strength',
        specialization: json['specialization'] as String?,
        bio: json['bio'] as String?,
        height: json['height'] as String? ?? '178 cm',
        weight: json['weight'] as String? ?? '74.5 kg',
      );
}

class UserProfileService {
  static const String _defaultProfileKey = 'u45_user_profile_data_v2';

  static SupabaseClient? get _client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  static UserProfile defaultMemberProfile = const UserProfile(
    fullName: 'Anagh Sanil',
    email: 'member@unit45.com',
    phone: '+91 98765 43210',
    address: 'Marine Drive, Kochi, Kerala 682031',
    gymBranch: GymBranches.vyttila,
    role: 'client',
    emergencyContact: '+91 98765 01234 (Dr. Sanil)',
    fitnessGoal: 'Hypertrophy & Strength',
    height: '178 cm',
    weight: '74.5 kg',
  );

  static UserProfile defaultCoachProfile = const UserProfile(
    fullName: 'Georgia Miller',
    email: 'georgia@unit45gym.com',
    phone: '+91 98450 11223',
    address: 'Panampilly Nagar, Kochi, Kerala 682036',
    gymBranch: GymBranches.vyttila,
    role: 'trainer',
    specialization: 'Strength, Mobility & Group Conditioning',
    bio: 'Lead S&C Performance Coach at Unit 45 with 7+ years of athlete programming experience.',
  );

  static UserProfile defaultAdminProfile = const UserProfile(
    fullName: 'Unit 45 Admin',
    email: 'admin@unit45gym.com',
    phone: '+91 98450 00045',
    address: 'Kochi, Kerala 682036',
    gymBranch: 'Unit 45 (All Branches)',
    role: 'admin',
    specialization: 'Club Owner & Operations',
    bio: 'Owner and Administrator at Unit 45 Fitness Academy.',
  );

  static final ValueNotifier<UserProfile> profileNotifier =
      ValueNotifier<UserProfile>(defaultMemberProfile);

  static UserProfile get currentProfile => profileNotifier.value;

  static String _storageKeyForUser(String? userId) {
    if (userId != null && userId.isNotEmpty) {
      return '${_defaultProfileKey}_$userId';
    }
    return _defaultProfileKey;
  }

  /// Initialize and load saved profile
  static Future<void> initialize() async {
    final client = _client;
    final user = client?.auth.currentUser;
    final emailLower = (user?.email ?? '').toLowerCase();
    final isTrainerUser = user != null &&
        ((user.userMetadata?['role'] == 'trainer') ||
            emailLower.endsWith('@unit45gym.com') ||
            AdminService.isInvitedTrainerEmail(emailLower));

    final fallback = isTrainerUser ? defaultCoachProfile : defaultMemberProfile;

    try {
      final prefs = await SharedPreferences.getInstance();
      final key = _storageKeyForUser(user?.id);
      final rawJson = prefs.getString(key);

      if (rawJson != null) {
        final map = jsonDecode(rawJson) as Map<String, dynamic>;
        var loaded = UserProfile.fromJson(map);
        // If the cached profile has the wrong role (e.g. stale 'client' cache for
        // an email that is now a pre-registered trainer), correct it here.
        if (!loaded.isTrainer && isTrainerUser) {
          loaded = loaded.copyWith(role: 'trainer');
        }
        profileNotifier.value = loaded;
        return;
      }
    } catch (_) {}

    if (user != null) {
      final meta = user.userMetadata ?? {};
      final emailLower2 = (user.email ?? '').toLowerCase();
      final isTrainerMeta = (meta['role'] == 'trainer') ||
          emailLower2.endsWith('@unit45gym.com') ||
          AdminService.isInvitedTrainerEmail(emailLower2);
      final role = isTrainerMeta ? 'trainer' : 'client';
      final name = (meta['full_name'] as String?) ?? (meta['name'] as String?) ?? fallback.fullName;
      final phone = (meta['phone'] as String?) ?? fallback.phone;
      final address = (meta['address'] as String?) ?? fallback.address;
      final branch = (meta['gym_branch'] as String?) ?? fallback.gymBranch;
      final spec = (meta['specialization'] as String?) ?? fallback.specialization;
      final bio = (meta['bio'] as String?) ?? fallback.bio;
      final emergency = (meta['emergency_contact'] as String?) ?? fallback.emergencyContact;
      final goal = (meta['fitness_goal'] as String?) ?? fallback.fitnessGoal;

      profileNotifier.value = UserProfile(
        fullName: name.isNotEmpty ? name : fallback.fullName,
        email: user.email ?? fallback.email,
        phone: phone,
        address: address,
        gymBranch: branch,
        role: role,
        specialization: spec,
        bio: bio,
        emergencyContact: emergency,
        fitnessGoal: goal,
        height: fallback.height,
        weight: fallback.weight,
      );
      await saveCurrentProfile();
    } else {
      profileNotifier.value = fallback;
    }
  }

  /// Save current profile locally and in Supabase metadata if logged in
  static Future<void> saveCurrentProfile() async {
    final client = _client;
    final user = client?.auth.currentUser;

    try {
      final prefs = await SharedPreferences.getInstance();
      final key = _storageKeyForUser(user?.id);
      final jsonStr = jsonEncode(profileNotifier.value.toJson());
      await prefs.setString(key, jsonStr);
    } catch (_) {}

    if (client != null && user != null) {
      try {
        final profile = profileNotifier.value;
        await client.auth.updateUser(
          UserAttributes(
            data: {
              'full_name': profile.fullName,
              'phone': profile.phone,
              'address': profile.address,
              'gym_branch': profile.gymBranch,
              'role': profile.role,
              'specialization': profile.specialization,
              'bio': profile.bio,
              'emergency_contact': profile.emergencyContact,
              'fitness_goal': profile.fitnessGoal,
            },
          ),
        );
        try {
          await client.from('profiles').update({
            'full_name': profile.fullName,
            'phone': profile.phone,
            'gym_branch': profile.gymBranch,
          }).eq('id', user.id);
        } catch (_) {}
        await MembershipService.fetchRemoteMembership();
      } catch (_) {}
    }
  }

  /// Update profile fields and notify all listeners
  static Future<void> updateProfile({
    String? fullName,
    String? phone,
    String? address,
    String? gymBranch,
    String? emergencyContact,
    String? fitnessGoal,
    String? specialization,
    String? bio,
    String? height,
    String? weight,
  }) async {
    profileNotifier.value = profileNotifier.value.copyWith(
      fullName: fullName,
      phone: phone,
      address: address,
      gymBranch: gymBranch,
      emergencyContact: emergencyContact,
      fitnessGoal: fitnessGoal,
      specialization: specialization,
      bio: bio,
      height: height,
      weight: weight,
    );
    await saveCurrentProfile();
  }

  /// Syncs newly logged-in user
  static Future<void> syncForUser(
    User user, {
    Map<String, dynamic>? profileRow,
  }) async {
    final meta = user.userMetadata ?? {};
    final emailLower = (user.email ?? '').toLowerCase();
    final dbRole = (profileRow?['role']?.toString() ?? '').toLowerCase();

    // Determine trainer status: check DB profile role, Supabase metadata role,
    // domain, or admin-invited emails list.
    final isTrainer = (dbRole == 'trainer' || dbRole == 'coach') ||
        (meta['role'] == 'trainer') ||
        emailLower.endsWith('@unit45gym.com') ||
        AdminService.isInvitedTrainerEmail(emailLower);

    final base = isTrainer ? defaultCoachProfile : defaultMemberProfile;
    final dbName = profileRow?['full_name']?.toString().trim() ?? '';
    final dbPhone = profileRow?['phone']?.toString().trim() ?? '';
    final dbBranch = profileRow?['gym_branch']?.toString().trim() ?? '';
    final dbEmail = profileRow?['email']?.toString().trim() ?? '';

    final name = dbName.isNotEmpty
        ? dbName
        : ((meta['full_name'] as String?) ?? base.fullName);
    final phone = dbPhone.isNotEmpty
        ? dbPhone
        : ((meta['phone'] as String?) ?? base.phone);
    final address = (meta['address'] as String?) ?? base.address;
    final branch = dbBranch.isNotEmpty
        ? dbBranch
        : ((meta['gym_branch'] as String?) ?? base.gymBranch);
    final spec = (meta['specialization'] as String?) ?? base.specialization;
    final bio = (meta['bio'] as String?) ?? base.bio;

    profileNotifier.value = UserProfile(
      fullName: name.isNotEmpty ? name : base.fullName,
      email: dbEmail.isNotEmpty ? dbEmail : (user.email ?? base.email),
      phone: phone,
      address: address,
      gymBranch: branch,
      role: isTrainer ? 'trainer' : (dbRole == 'admin' ? 'admin' : 'client'),
      specialization: spec,
      bio: bio,
      emergencyContact: (meta['emergency_contact'] as String?) ?? base.emergencyContact,
      fitnessGoal: (meta['fitness_goal'] as String?) ?? base.fitnessGoal,
      height: base.height,
      weight: base.weight,
    );
    await saveCurrentProfile();
  }

  /// Reset to defaults on sign out
  static Future<void> resetToDefault({bool isTrainer = false}) async {
    profileNotifier.value = isTrainer ? defaultCoachProfile : defaultMemberProfile;
  }

  /// Switch profile state to Admin / Club Owner
  static Future<void> resetToAdmin() async {
    profileNotifier.value = defaultAdminProfile;
  }
}
