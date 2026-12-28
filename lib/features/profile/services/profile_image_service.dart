import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:fitnessapp/core/sync/gym_sync_service.dart';
import 'package:fitnessapp/features/admin/services/admin_service.dart';
import 'package:fitnessapp/features/profile/services/user_profile_service.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileImageService {
  static const String _avatarStorageKey = 'u45_user_avatar_url';
  static const String _kycVerifiedKey = 'u45_kyc_verified';
  static const String _kycIdTypeKey = 'u45_kyc_id_type';
  static const String _kycIdNumberKey = 'u45_kyc_id_number';
  static const String _kycDocFrontKey = 'u45_kyc_doc_front';
  static const String _kycSelfieKey = 'u45_kyc_selfie';

  static String _userAvatarKey(String? userId) =>
      userId != null && userId.isNotEmpty
          ? 'u45_user_avatar_url_$userId'
          : _avatarStorageKey;

  static String _emailAvatarKey(String? email) {
    final clean = (email ?? '').trim().toLowerCase();
    return clean.isNotEmpty ? 'u45_avatar_email_$clean' : _avatarStorageKey;
  }

  static bool _isTrainerAccount(User? user) {
    if (UserProfileService.currentProfile.isTrainer) return true;
    final email = (user?.email ?? UserProfileService.currentProfile.email)
        .trim()
        .toLowerCase();
    if (email.endsWith('@unit45gym.com')) return true;
    if (email.isNotEmpty && AdminService.isInvitedTrainerEmail(email)) {
      return true;
    }
    final roleMeta = (user?.userMetadata?['role'] as String?)?.toLowerCase();
    return roleMeta == 'trainer';
  }

  static String _userKycVerifiedKey(String? userId) =>
      userId != null && userId.isNotEmpty
          ? 'u45_kyc_verified_$userId'
          : _kycVerifiedKey;

  static String _userKycIdTypeKey(String? userId) =>
      userId != null && userId.isNotEmpty
          ? 'u45_kyc_id_type_$userId'
          : _kycIdTypeKey;

  static String _userKycIdNumberKey(String? userId) =>
      userId != null && userId.isNotEmpty
          ? 'u45_kyc_id_number_$userId'
          : _kycIdNumberKey;

  static String _userKycDocFrontKey(String? userId) =>
      userId != null && userId.isNotEmpty
          ? 'u45_kyc_doc_front_$userId'
          : _kycDocFrontKey;

  static String _userKycSelfieKey(String? userId) =>
      userId != null && userId.isNotEmpty
          ? 'u45_kyc_selfie_$userId'
          : _kycSelfieKey;

  /// Default avatar (empty string so UI falls back to the "45" monogram)
  static const String defaultAvatar = '';

  /// Default coach avatar (empty string so UI falls back to the "45" monogram)
  static const String defaultCoachAvatar = '';

  /// Returns true if [url] is empty or points to a removed stock/dummy photo.
  static bool isStockAvatarUrl(String? url) {
    final clean = (url ?? '').trim().toLowerCase();
    return clean.isEmpty ||
        clean.contains('images.unsplash.com') ||
        clean.contains('images.pexels.com') ||
        clean.contains('assets/images/dummy/');
  }

  /// Official Unit 45 "45" monogram widget used whenever no photo is uploaded.
  static Widget buildMonogram45({double size = 44}) {
    final pad = (size * 0.2).clamp(4.0, 18.0);
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Color(0xFF090A0B),
        shape: BoxShape.circle,
      ),
      padding: EdgeInsets.all(pad),
      child: Image.asset(
        'assets/images/unit45_emblem_white.png',
        fit: BoxFit.contain,
      ),
    );
  }

  static const String _coachAvatarStorageKey = 'u45_coach_avatar_url';

  /// Curated member presets (removed so users upload their own photo or use the "45" monogram)
  static const List<String> avatarPresets = [];

  /// Curated coach presets (removed so users upload their own photo or use the "45" monogram)
  static const List<String> coachAvatarPresets = [];

  static final ValueNotifier<String> avatarNotifier =
      ValueNotifier<String>(defaultAvatar);

  static final ValueNotifier<String> coachAvatarNotifier =
      ValueNotifier<String>(defaultCoachAvatar);

  static final ValueNotifier<bool> kycVerifiedNotifier =
      ValueNotifier<bool>(false);

  static final ValueNotifier<String> kycIdTypeNotifier =
      ValueNotifier<String>('Passport');

  static final ValueNotifier<String> kycIdNumberNotifier =
      ValueNotifier<String>('');

  static final ValueNotifier<String?> kycDocFrontNotifier =
      ValueNotifier<String?>(null);

  static final ValueNotifier<String?> kycSelfieNotifier =
      ValueNotifier<String?>(null);

  static final ImagePicker _picker = ImagePicker();
  static StreamSubscription<AuthState>? _authSubscription;
  static bool _syncRegistered = false;

  static Map<String, dynamic> exportAvatarsMap() {
    final uid = Supabase.instance.client.auth.currentUser?.id ?? 'guest_user';
    final map = <String, dynamic>{
      'user_id': uid,
    };
    final cAv = avatarNotifier.value;
    if (cAv.isNotEmpty && !isStockAvatarUrl(cAv) && cAv.length <= 28000) {
      map['clientAvatar'] = cAv;
    }
    final tAv = coachAvatarNotifier.value;
    if (tAv.isNotEmpty && !isStockAvatarUrl(tAv) && tAv.length <= 28000) {
      map['coachAvatar'] = tAv;
    }
    return map;
  }

  static Future<void> importAvatarsMap(dynamic data) async {
    if (data is! Map) return;
    try {
      final uid = Supabase.instance.client.auth.currentUser?.id;
      final incomingUserId = data['user_id']?.toString();
      // Ignore cross-user sync broadcasts so another user's photo never overwrites ours
      if (uid != null) {
        if (incomingUserId == null ||
            incomingUserId.isEmpty ||
            incomingUserId != uid) {
          return;
        }
      } else if (incomingUserId != null &&
          incomingUserId.isNotEmpty &&
          incomingUserId != 'guest_user') {
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      final incomingClient = data['clientAvatar'] as String?;
      if (incomingClient != null &&
          incomingClient.isNotEmpty &&
          !isStockAvatarUrl(incomingClient) &&
          incomingClient != coachAvatarNotifier.value) {
        avatarNotifier.value = incomingClient;
        await prefs.setString(_avatarStorageKey, incomingClient);
        if (uid != null) {
          await prefs.setString(_userAvatarKey(uid), incomingClient);
        }
      }
      final incomingCoach = data['coachAvatar'] as String?;
      if (incomingCoach != null &&
          incomingCoach.isNotEmpty &&
          !isStockAvatarUrl(incomingCoach)) {
        coachAvatarNotifier.value = incomingCoach;
        await prefs.setString(_coachAvatarStorageKey, incomingCoach);
        if (uid != null) {
          await prefs.setString(_userAvatarKey(uid), incomingCoach);
        }
      }
    } catch (e) {
      debugPrint('ProfileImageService.importAvatarsMap error: $e');
    }
  }

  /// Initialize and load saved avatar & KYC data, and attach auth listener
  static Future<void> initialize() async {
    if (!_syncRegistered) {
      _syncRegistered = true;
      GymSyncService.registerModule(
        key: 'profile_avatars',
        exporter: exportAvatarsMap,
        importer: importAvatarsMap,
      );
    }
    try {
      await syncForCurrentUser();

      _authSubscription?.cancel();
      _authSubscription =
          Supabase.instance.client.auth.onAuthStateChange.listen((data) async {
        if (data.session != null && data.session?.user != null) {
          await syncForCurrentUser(user: data.session?.user);
        } else {
          await resetToDefault();
        }
      });
    } catch (e) {
      debugPrint('ProfileImageService.initialize error: $e');
    }
  }

  /// Syncs avatar & KYC for the current logged in user (from local storage + Supabase metadata)
  static Future<void> syncForCurrentUser({User? user}) async {
    try {
      final activeUser = user ?? Supabase.instance.client.auth.currentUser;
      final prefs = await SharedPreferences.getInstance();
      final userId = activeUser?.id;
      final activeEmail =
          (activeUser?.email ?? UserProfileService.currentProfile.email)
              .trim()
              .toLowerCase();
      final isTrainerUser = _isTrainerAccount(activeUser);

      // 1. Check user-scoped & email-scoped local storage first (never fall back to global keys across accounts)
      String? savedAvatar;
      if (!isTrainerUser) {
        if (activeEmail.isNotEmpty) {
          savedAvatar = prefs.getString(_emailAvatarKey(activeEmail));
        }
        if ((savedAvatar == null || savedAvatar.isEmpty) && userId != null) {
          savedAvatar = prefs.getString(_userAvatarKey(userId));
        }
      }

      // 2. Fetch authoritative avatar_url from public.profiles & auth metadata
      String? remoteProfileAvatar;
      if (userId != null) {
        try {
          final rows = await Supabase.instance.client
              .from('profiles')
              .select('avatar_url')
              .eq('id', userId)
              .limit(1);
          if (rows.isNotEmpty) {
            final val = rows.first['avatar_url']?.toString().trim();
            if (val != null && val.isNotEmpty && !isStockAvatarUrl(val)) {
              remoteProfileAvatar = val;
            }
          }
        } catch (_) {}
      }

      if (activeUser != null) {
        final meta = activeUser.userMetadata;
        if (meta != null) {
          final remoteAvatar =
              remoteProfileAvatar ?? (meta['avatar_url'] as String?)?.trim();
          if (remoteAvatar != null &&
              remoteAvatar.isNotEmpty &&
              !isStockAvatarUrl(remoteAvatar)) {
            savedAvatar = remoteAvatar;
            if (userId != null) {
              await prefs.setString(_userAvatarKey(userId), savedAvatar);
            }
            if (activeEmail.isNotEmpty) {
              await prefs.setString(_emailAvatarKey(activeEmail), savedAvatar);
            }
          }

          if (meta['kyc_verified'] != null) {
            kycVerifiedNotifier.value = meta['kyc_verified'] == true;
          } else if (userId != null) {
            kycVerifiedNotifier.value =
                prefs.getBool(_userKycVerifiedKey(userId)) ?? false;
          }

          if (meta['kyc_id_type'] != null) {
            kycIdTypeNotifier.value = meta['kyc_id_type'].toString();
          } else if (userId != null) {
            kycIdTypeNotifier.value =
                prefs.getString(_userKycIdTypeKey(userId)) ?? 'Passport';
          }
        }
      }

      // 3. Sync coach avatar (strictly isolated and synced with public.profiles)
      String? savedCoachAvatar;
      if (isTrainerUser && activeEmail.isNotEmpty) {
        savedCoachAvatar = prefs.getString(_emailAvatarKey(activeEmail));
      }
      if ((savedCoachAvatar == null || savedCoachAvatar.isEmpty) &&
          isTrainerUser &&
          userId != null) {
        savedCoachAvatar = prefs.getString(_userAvatarKey(userId));
      }

      if (activeUser != null && isTrainerUser) {
        final meta = activeUser.userMetadata;
        final remoteCoach = remoteProfileAvatar ??
            (meta?['coach_avatar_url'] as String?)?.trim() ??
            (meta?['avatar_url'] as String?)?.trim();
        if (remoteCoach != null &&
            remoteCoach.isNotEmpty &&
            !isStockAvatarUrl(remoteCoach)) {
          savedCoachAvatar = remoteCoach;
          if (userId != null) {
            await prefs.setString(_userAvatarKey(userId), savedCoachAvatar);
          }
          if (activeEmail.isNotEmpty) {
            await prefs.setString(_emailAvatarKey(activeEmail), savedCoachAvatar);
          }
        }
      }

      if (savedCoachAvatar != null &&
          (isStockAvatarUrl(savedCoachAvatar) ||
              savedCoachAvatar == savedAvatar ||
              (savedAvatar != null &&
                  savedAvatar.isNotEmpty &&
                  savedCoachAvatar == savedAvatar))) {
        savedCoachAvatar = defaultCoachAvatar;
        await prefs.setString(_coachAvatarStorageKey, defaultCoachAvatar);
      }

      if (savedCoachAvatar != null &&
          savedCoachAvatar.trim().isNotEmpty &&
          !isStockAvatarUrl(savedCoachAvatar)) {
        coachAvatarNotifier.value = savedCoachAvatar.trim();
      } else {
        coachAvatarNotifier.value = defaultCoachAvatar;
      }

      if (!isTrainerUser) {
        if (savedAvatar != null &&
            (isStockAvatarUrl(savedAvatar) || savedAvatar == savedCoachAvatar)) {
          savedAvatar = defaultAvatar;
          await prefs.setString(_avatarStorageKey, defaultAvatar);
          if (userId != null) {
            await prefs.setString(_userAvatarKey(userId), defaultAvatar);
          }
        }
        if (savedAvatar != null &&
            savedAvatar.trim().isNotEmpty &&
            !isStockAvatarUrl(savedAvatar)) {
          avatarNotifier.value = savedAvatar.trim();
        } else {
          avatarNotifier.value = defaultAvatar;
        }
      } else {
        final clientSaved = prefs.getString(_avatarStorageKey);
        if (clientSaved != null &&
            clientSaved.trim().isNotEmpty &&
            !isStockAvatarUrl(clientSaved) &&
            clientSaved != savedCoachAvatar) {
          avatarNotifier.value = clientSaved.trim();
        } else {
          avatarNotifier.value = defaultAvatar;
        }
      }
    } catch (e) {
      debugPrint('ProfileImageService.syncForCurrentUser error: $e');
    }
  }

  /// Reset to default avatar on logout
  static Future<void> resetToDefault() async {
    avatarNotifier.value = defaultAvatar;
    coachAvatarNotifier.value = defaultCoachAvatar;
    kycVerifiedNotifier.value = false;
    kycIdTypeNotifier.value = 'Passport';
    kycIdNumberNotifier.value = '';
    kycDocFrontNotifier.value = null;
    kycSelfieNotifier.value = null;
  }

  /// Update avatar URL or base64 data
  static Future<void> setAvatar(String urlOrPath) async {
    avatarNotifier.value = urlOrPath;

    try {
      final prefs = await SharedPreferences.getInstance();
      final user = Supabase.instance.client.auth.currentUser;
      final activeEmail =
          (user?.email ?? UserProfileService.currentProfile.email)
              .trim()
              .toLowerCase();

      await prefs.setString(_avatarStorageKey, urlOrPath);
      final isTrainer = _isTrainerAccount(user);
      if (!isTrainer) {
        if (activeEmail.isNotEmpty) {
          await prefs.setString(_emailAvatarKey(activeEmail), urlOrPath);
        }
        if (user != null) {
          await prefs.setString(_userAvatarKey(user.id), urlOrPath);
          // Only sync lightweight URLs to Supabase Auth metadata (base64 exceeds JWT limits)
          if (!urlOrPath.startsWith('data:image')) {
            _syncMetadata({'avatar_url': urlOrPath});
          }
        }
      }
    } catch (e) {
      debugPrint('ProfileImageService.setAvatar error: $e');
    }
    await GymSyncService.broadcast('profile_avatars_updated');
  }

  /// Update coach avatar URL or base64 data
  static Future<void> setCoachAvatar(String urlOrPath) async {
    coachAvatarNotifier.value = urlOrPath;

    try {
      final prefs = await SharedPreferences.getInstance();
      final user = Supabase.instance.client.auth.currentUser;
      final activeEmail =
          (user?.email ?? UserProfileService.currentProfile.email)
              .trim()
              .toLowerCase();

      await prefs.setString(_coachAvatarStorageKey, urlOrPath);
      final isTrainer = _isTrainerAccount(user);
      if (isTrainer) {
        if (activeEmail.isNotEmpty) {
          await prefs.setString(_emailAvatarKey(activeEmail), urlOrPath);
        }
        if (user != null) {
          await prefs.setString(_userAvatarKey(user.id), urlOrPath);
          if (!urlOrPath.startsWith('data:image')) {
            _syncMetadata({
              'avatar_url': urlOrPath,
              'coach_avatar_url': urlOrPath,
            });
          }
        }
      }
    } catch (e) {
      debugPrint('ProfileImageService.setCoachAvatar error: $e');
    }
    await GymSyncService.broadcast('profile_avatars_updated');
  }

  /// Universal avatar builder supporting base64 data URLs, network URLs, and fallbacks
  static Widget buildAvatarWidget(
    String source, {
    double size = 50,
    Widget? fallback,
  }) {
    if (source.startsWith('data:image')) {
      try {
        final commaIdx = source.indexOf(',');
        final base64Str =
            commaIdx != -1 ? source.substring(commaIdx + 1) : source;
        return Image.memory(
          base64Decode(base64Str),
          width: size,
          height: size,
          fit: BoxFit.cover,
        );
      } catch (_) {}
    }

    if (isStockAvatarUrl(source)) {
      return fallback ?? buildMonogram45(size: size);
    }

    return Image.network(
      source.trim(),
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) =>
          fallback ?? buildMonogram45(size: size),
    );
  }

  /// Pick image bytes from device gallery for cropping without immediately setting avatar
  static Future<Uint8List?> pickImageBytesFromGallery() async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 92,
      );
      if (file != null) {
        return await file.readAsBytes();
      }
    } catch (e) {
      debugPrint('ProfileImageService.pickImageBytesFromGallery error: $e');
    }
    return null;
  }

  /// Capture image bytes with camera for cropping without immediately setting avatar
  static Future<Uint8List?> takePhotoBytesWithCamera() async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 92,
      );
      if (file != null) {
        return await file.readAsBytes();
      }
    } catch (e) {
      debugPrint('ProfileImageService.takePhotoBytesWithCamera error: $e');
    }
    return null;
  }

  /// Resolves raw image bytes from either a base64 data URL or remote HTTP/HTTPS URL
  static Future<Uint8List?> resolveImageBytes(String source) async {
    final clean = source.trim();
    if (clean.isEmpty) return null;

    if (clean.startsWith('data:image')) {
      try {
        final commaIdx = clean.indexOf(',');
        final base64Str =
            commaIdx != -1 ? clean.substring(commaIdx + 1) : clean;
        return base64Decode(base64Str);
      } catch (e) {
        debugPrint('ProfileImageService.resolveImageBytes base64 error: $e');
        return null;
      }
    }

    if (clean.startsWith('http://') || clean.startsWith('https://')) {
      try {
        final response = await http
            .get(Uri.parse(clean))
            .timeout(const Duration(seconds: 12));
        if (response.statusCode == 200) {
          return response.bodyBytes;
        }
      } catch (e) {
        debugPrint('ProfileImageService.resolveImageBytes network error: $e');
        return null;
      }
    }

    return null;
  }

  /// Pick image from device gallery (auto-sets avatar)
  static Future<String?> pickImageFromGallery() async {
    try {
      final bytes = await pickImageBytesFromGallery();
      if (bytes != null) {
        final base64Image = 'data:image/jpeg;base64,${base64Encode(bytes)}';
        await setAvatar(base64Image);
        return base64Image;
      }
    } catch (e) {
      debugPrint('ProfileImageService.pickImageFromGallery error: $e');
    }
    return null;
  }

  /// Capture image with camera (auto-sets avatar)
  static Future<String?> takePhotoWithCamera() async {
    try {
      final bytes = await takePhotoBytesWithCamera();
      if (bytes != null) {
        final base64Image = 'data:image/jpeg;base64,${base64Encode(bytes)}';
        await setAvatar(base64Image);
        return base64Image;
      }
    } catch (e) {
      debugPrint('ProfileImageService.takePhotoWithCamera error: $e');
    }
    return null;
  }

  /// Pick an ID or document image for KYC
  static Future<String?> pickKycDocument({bool fromCamera = false}) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
      if (file != null) {
        final bytes = await file.readAsBytes();
        return 'data:image/jpeg;base64,${base64Encode(bytes)}';
      }
    } catch (e) {
      debugPrint('ProfileImageService.pickKycDocument error: $e');
    }
    return null;
  }

  /// Save KYC verification submission
  static Future<bool> submitKycVerification({
    required String idType,
    required String idNumber,
    String? docFrontBase64,
    String? selfieBase64,
  }) async {
    try {
      kycVerifiedNotifier.value = true;
      kycIdTypeNotifier.value = idType;
      kycIdNumberNotifier.value = idNumber;
      if (docFrontBase64 != null) kycDocFrontNotifier.value = docFrontBase64;
      if (selfieBase64 != null) {
        kycSelfieNotifier.value = selfieBase64;
        // Optionally update avatar to the verified selfie
        await setAvatar(selfieBase64);
      }

      final prefs = await SharedPreferences.getInstance();
      final user = Supabase.instance.client.auth.currentUser;
      final userId = user?.id;

      await prefs.setBool(_kycVerifiedKey, true);
      await prefs.setString(_kycIdTypeKey, idType);
      await prefs.setString(_kycIdNumberKey, idNumber);
      if (userId != null) {
        await prefs.setBool(_userKycVerifiedKey(userId), true);
        await prefs.setString(_userKycIdTypeKey(userId), idType);
        await prefs.setString(_userKycIdNumberKey(userId), idNumber);
      }
      if (docFrontBase64 != null) {
        await prefs.setString(_kycDocFrontKey, docFrontBase64);
        if (userId != null) {
          await prefs.setString(_userKycDocFrontKey(userId), docFrontBase64);
        }
      }
      if (selfieBase64 != null) {
        await prefs.setString(_kycSelfieKey, selfieBase64);
        if (userId != null) {
          await prefs.setString(_userKycSelfieKey(userId), selfieBase64);
        }
      }

      // Background update in Supabase
      _syncMetadata({
        'kyc_verified': true,
        'kyc_id_type': idType,
        'kyc_id_number': idNumber,
        'kyc_verified_at': DateTime.now().toIso8601String(),
      });

      return true;
    } catch (e) {
      debugPrint('ProfileImageService.submitKycVerification error: $e');
      return false;
    }
  }

  static Future<void> _syncMetadata(Map<String, dynamic> data) async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        await Supabase.instance.client.auth
            .updateUser(UserAttributes(data: data))
            .timeout(const Duration(seconds: 3));
        final avatarUrl = data['avatar_url']?.toString();
        if (avatarUrl != null) {
          await Supabase.instance.client
              .from('profiles')
              .update({'avatar_url': avatarUrl})
              .eq('id', user.id)
              .timeout(const Duration(seconds: 3));
        }
      }
    } catch (_) {}
  }
}
