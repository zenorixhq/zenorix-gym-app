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

  /// Default athletic avatar
  static const String defaultAvatar =
      'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=400&q=80';

  /// Default coach avatar (Georgia Miller)
  static const String defaultCoachAvatar =
      'https://images.unsplash.com/photo-1594381898411-846e7d193883?auto=format&fit=crop&w=400&q=80';

  static const String _coachAvatarStorageKey = 'u45_coach_avatar_url';

  /// Curated member presets
  static const List<String> avatarPresets = [
    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1517841905240-472988babdf9?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?auto=format&fit=crop&w=400&q=80',
  ];

  /// Curated coach presets
  static const List<String> coachAvatarPresets = [
    'https://images.unsplash.com/photo-1594381898411-846e7d193883?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1567013127542-490d757e51fc?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1548690312-e3b507d8c110?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?auto=format&fit=crop&w=400&q=80',
  ];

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
    final map = <String, dynamic>{};
    final cAv = avatarNotifier.value;
    if (cAv.isNotEmpty && cAv != defaultAvatar && cAv.length <= 28000) {
      map['clientAvatar'] = cAv;
    }
    final tAv = coachAvatarNotifier.value;
    if (tAv.isNotEmpty && tAv != defaultCoachAvatar && tAv.length <= 28000) {
      map['coachAvatar'] = tAv;
    }
    return map;
  }

  static Future<void> importAvatarsMap(dynamic data) async {
    if (data is! Map) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final incomingClient = data['clientAvatar'] as String?;
      if (incomingClient != null &&
          incomingClient.isNotEmpty &&
          incomingClient != defaultCoachAvatar &&
          incomingClient != coachAvatarNotifier.value) {
        avatarNotifier.value = incomingClient;
        await prefs.setString(_avatarStorageKey, incomingClient);
      }
      final incomingCoach = data['coachAvatar'] as String?;
      if (incomingCoach != null &&
          incomingCoach.isNotEmpty &&
          incomingCoach != defaultAvatar) {
        coachAvatarNotifier.value = incomingCoach;
        await prefs.setString(_coachAvatarStorageKey, incomingCoach);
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

      // 1. Check user-scoped & email-scoped local storage first (only for non-trainer accounts
      // so trainer email/user keys never collide with client avatar or trigger coach reset)
      String? savedAvatar;
      if (!isTrainerUser) {
        if (activeEmail.isNotEmpty) {
          savedAvatar = prefs.getString(_emailAvatarKey(activeEmail));
        }
        if ((savedAvatar == null || savedAvatar.isEmpty) && userId != null) {
          savedAvatar = prefs.getString(_userAvatarKey(userId));
        }
      }
      // Fallback to legacy global client key
      savedAvatar ??= prefs.getString(_avatarStorageKey);

      final hasLocalCroppedAvatar =
          savedAvatar != null && savedAvatar.startsWith('data:image');

      // 2. Check remote Supabase user metadata (never overwrite local cropped image)
      if (activeUser != null) {
        final meta = activeUser.userMetadata;
        if (meta != null) {
          final remoteAvatar = meta['avatar_url'] as String?;
          if (!hasLocalCroppedAvatar &&
              remoteAvatar != null &&
              remoteAvatar.trim().isNotEmpty) {
            savedAvatar = remoteAvatar.trim();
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

      // 3. Sync coach avatar (Strictly isolated from client avatar)
      String? savedCoachAvatar;
      if (isTrainerUser && activeEmail.isNotEmpty) {
        savedCoachAvatar = prefs.getString(_emailAvatarKey(activeEmail));
      }
      if ((savedCoachAvatar == null || savedCoachAvatar.isEmpty) &&
          isTrainerUser &&
          userId != null) {
        savedCoachAvatar = prefs.getString(_userAvatarKey(userId));
      }
      savedCoachAvatar ??= prefs.getString(_coachAvatarStorageKey);

      final hasLocalCroppedCoachAvatar =
          savedCoachAvatar != null && savedCoachAvatar.startsWith('data:image');

      if (activeUser != null && isTrainerUser) {
        final meta = activeUser.userMetadata;
        if (meta != null) {
          final remoteCoach = meta['coach_avatar_url'] as String?;
          if (!hasLocalCroppedCoachAvatar &&
              remoteCoach != null &&
              remoteCoach.trim().isNotEmpty) {
            savedCoachAvatar = remoteCoach.trim();
            await prefs.setString(_coachAvatarStorageKey, savedCoachAvatar);
          }
        }
      }

      // If coach avatar in storage was contaminated with client avatar, reset to clean Georgia Miller photo
      if (savedCoachAvatar != null &&
          (savedCoachAvatar == savedAvatar ||
              savedCoachAvatar == defaultAvatar ||
              (savedAvatar != null &&
                  savedAvatar.isNotEmpty &&
                  savedCoachAvatar == savedAvatar))) {
        savedCoachAvatar = defaultCoachAvatar;
        await prefs.setString(_coachAvatarStorageKey, defaultCoachAvatar);
      }

      if (savedCoachAvatar != null && savedCoachAvatar.trim().isNotEmpty) {
        coachAvatarNotifier.value = savedCoachAvatar.trim();
      } else {
        coachAvatarNotifier.value = defaultCoachAvatar;
      }

      if (!isTrainerUser) {
        // Self-heal: If client avatar in storage was contaminated with coach photo, restore clean client avatar
        if (savedAvatar != null &&
            (savedAvatar == defaultCoachAvatar ||
                savedAvatar == savedCoachAvatar ||
                savedAvatar.contains('photo-1594381898411-846e7d193883'))) {
          savedAvatar = defaultAvatar;
          await prefs.setString(_avatarStorageKey, defaultAvatar);
          if (userId != null) {
            await prefs.setString(_userAvatarKey(userId), defaultAvatar);
          }
        }
        if (savedAvatar != null && savedAvatar.trim().isNotEmpty) {
          avatarNotifier.value = savedAvatar.trim();
        } else {
          avatarNotifier.value = defaultAvatar;
        }
      } else {
        // When trainer is logged in, load the client's saved avatar (never coach photo)
        final clientSaved = prefs.getString(_avatarStorageKey);
        if (clientSaved != null &&
            clientSaved.trim().isNotEmpty &&
            clientSaved != defaultCoachAvatar &&
            clientSaved != savedCoachAvatar &&
            !clientSaved.contains('photo-1594381898411-846e7d193883')) {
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

    final targetUrl = source.isNotEmpty ? source : defaultCoachAvatar;
    return Image.network(
      targetUrl,
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) =>
          fallback ??
          Container(
            width: size,
            height: size,
            color: const Color(0xFFF1F5F9),
            child: const Icon(Icons.person, color: Color(0xFF94A3B8)),
          ),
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
      }
    } catch (_) {}
  }
}
