import 'dart:convert';
import 'package:flutter/foundation.dart';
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

  /// Default athletic avatar
  static const String defaultAvatar =
      'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=400&q=80';

  /// Curated member presets
  static const List<String> avatarPresets = [
    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1517841905240-472988babdf9?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?auto=format&fit=crop&w=400&q=80',
  ];

  static final ValueNotifier<String> avatarNotifier =
      ValueNotifier<String>(defaultAvatar);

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

  /// Initialize and load saved avatar & KYC data
  static Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final savedAvatar = prefs.getString(_avatarStorageKey);
      if (savedAvatar != null && savedAvatar.isNotEmpty) {
        avatarNotifier.value = savedAvatar;
      }

      kycVerifiedNotifier.value = prefs.getBool(_kycVerifiedKey) ?? false;
      kycIdTypeNotifier.value = prefs.getString(_kycIdTypeKey) ?? 'Passport';
      kycIdNumberNotifier.value = prefs.getString(_kycIdNumberKey) ?? '';
      kycDocFrontNotifier.value = prefs.getString(_kycDocFrontKey);
      kycSelfieNotifier.value = prefs.getString(_kycSelfieKey);

      // Check remote Supabase user metadata if available
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        final meta = user.userMetadata;
        if (meta != null) {
          if (meta['avatar_url'] != null &&
              meta['avatar_url'].toString().isNotEmpty) {
            avatarNotifier.value = meta['avatar_url'].toString();
          }
          if (meta['kyc_verified'] != null) {
            kycVerifiedNotifier.value = meta['kyc_verified'] == true;
          }
          if (meta['kyc_id_type'] != null) {
            kycIdTypeNotifier.value = meta['kyc_id_type'].toString();
          }
        }
      }
    } catch (e) {
      debugPrint('ProfileImageService.initialize error: $e');
    }
  }

  /// Update avatar URL or base64 data
  static Future<void> setAvatar(String urlOrPath) async {
    avatarNotifier.value = urlOrPath;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_avatarStorageKey, urlOrPath);

      // Background update in Supabase
      _syncMetadata({'avatar_url': urlOrPath});
    } catch (e) {
      debugPrint('ProfileImageService.setAvatar error: $e');
    }
  }

  /// Pick image from device gallery
  static Future<String?> pickImageFromGallery() async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (file != null) {
        final bytes = await file.readAsBytes();
        final base64Image = 'data:image/jpeg;base64,${base64Encode(bytes)}';
        await setAvatar(base64Image);
        return base64Image;
      }
    } catch (e) {
      debugPrint('ProfileImageService.pickImageFromGallery error: $e');
    }
    return null;
  }

  /// Capture image with camera
  static Future<String?> takePhotoWithCamera() async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (file != null) {
        final bytes = await file.readAsBytes();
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
      await prefs.setBool(_kycVerifiedKey, true);
      await prefs.setString(_kycIdTypeKey, idType);
      await prefs.setString(_kycIdNumberKey, idNumber);
      if (docFrontBase64 != null) {
        await prefs.setString(_kycDocFrontKey, docFrontBase64);
      }
      if (selfieBase64 != null) {
        await prefs.setString(_kycSelfieKey, selfieBase64);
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
