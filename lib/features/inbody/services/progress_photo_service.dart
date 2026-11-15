import 'dart:convert';
import 'package:fitnessapp/features/inbody/models/progress_photo_record.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProgressPhotoService {
  static const String _storageKey = 'u45_private_progress_photos';

  static final ValueNotifier<List<ProgressPhotoRecord>> photosNotifier =
      ValueNotifier<List<ProgressPhotoRecord>>(_defaultPhotos);

  static final ImagePicker _picker = ImagePicker();

  /// Curated realistic transformation timeline
  static List<ProgressPhotoRecord> get _defaultPhotos => [
        ProgressPhotoRecord(
          id: 'photo_week_12_before',
          date: DateTime.now().subtract(const Duration(days: 84)),
          imageUrl:
              'https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?auto=format&fit=crop&w=600&q=80',
          weightKg: 84.0,
          bodyFatPercentage: 22.5,
          pose: 'Front',
          notes: 'Baseline Day 1 · Starting 12-week transformation program.',
          isBefore: true,
          isAfter: false,
        ),
        ProgressPhotoRecord(
          id: 'photo_week_8',
          date: DateTime.now().subtract(const Duration(days: 56)),
          imageUrl:
              'https://images.unsplash.com/photo-1581009146145-b5ef050c2e1e?auto=format&fit=crop&w=600&q=80',
          weightKg: 82.2,
          bodyFatPercentage: 20.0,
          pose: 'Front',
          notes: 'Week 4 check-in · Noticed shoulders widening and posture improving.',
          isBefore: false,
          isAfter: false,
        ),
        ProgressPhotoRecord(
          id: 'photo_week_4',
          date: DateTime.now().subtract(const Duration(days: 28)),
          imageUrl:
              'https://images.unsplash.com/photo-1584466977773-e625c37cdd50?auto=format&fit=crop&w=600&q=80',
          weightKg: 80.5,
          bodyFatPercentage: 17.8,
          pose: 'Front',
          notes: 'Week 8 check-in · Abdominal definition becoming visible.',
          isBefore: false,
          isAfter: false,
        ),
        ProgressPhotoRecord(
          id: 'photo_today_after',
          date: DateTime.now(),
          imageUrl:
              'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?auto=format&fit=crop&w=600&q=80',
          weightKg: 78.5,
          bodyFatPercentage: 15.2,
          pose: 'Front',
          notes: 'Current Week 12 · Down 5.5 kg and lean muscle mass preserved!',
          isBefore: false,
          isAfter: true,
        ),
      ];

  /// Initialize and load saved progress photos
  static Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(raw);
        final list = decoded
            .map((item) =>
                ProgressPhotoRecord.fromJson(item as Map<String, dynamic>))
            .toList();
        if (list.isNotEmpty) {
          photosNotifier.value = list;
        }
      }
    } catch (e) {
      debugPrint('ProgressPhotoService.initialize error: $e');
    }
  }

  /// Get the active Before photo
  static ProgressPhotoRecord get beforePhoto {
    final list = photosNotifier.value;
    final found = list.where((p) => p.isBefore).toList();
    if (found.isNotEmpty) return found.first;
    return list.first;
  }

  /// Get the active After photo
  static ProgressPhotoRecord get afterPhoto {
    final list = photosNotifier.value;
    final found = list.where((p) => p.isAfter).toList();
    if (found.isNotEmpty) return found.first;
    return list.last;
  }

  /// Pick an image from camera or gallery and return base64 data
  static Future<String?> pickImage({bool fromCamera = true}) async {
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
      debugPrint('ProgressPhotoService.pickImage error: $e');
    }
    return null;
  }

  /// Add a new photo record
  static Future<void> addPhoto(ProgressPhotoRecord newRecord) async {
    final currentList = List<ProgressPhotoRecord>.from(photosNotifier.value);

    // If new record is set as Before, unset previous Before
    if (newRecord.isBefore) {
      for (var i = 0; i < currentList.length; i++) {
        if (currentList[i].isBefore) {
          currentList[i] = currentList[i].copyWith(isBefore: false);
        }
      }
    }

    // If new record is set as After, unset previous After
    if (newRecord.isAfter) {
      for (var i = 0; i < currentList.length; i++) {
        if (currentList[i].isAfter) {
          currentList[i] = currentList[i].copyWith(isAfter: false);
        }
      }
    }

    currentList.add(newRecord);
    // Sort by date ascending
    currentList.sort((a, b) => a.date.compareTo(b.date));

    photosNotifier.value = currentList;
    await _persist();
  }

  /// Designate a photo as the baseline "Before" photo
  static Future<void> setAsBefore(String id) async {
    final list = photosNotifier.value.map((p) {
      return p.copyWith(isBefore: p.id == id);
    }).toList();
    photosNotifier.value = list;
    await _persist();
  }

  /// Designate a photo as the current "After" photo
  static Future<void> setAsAfter(String id) async {
    final list = photosNotifier.value.map((p) {
      return p.copyWith(isAfter: p.id == id);
    }).toList();
    photosNotifier.value = list;
    await _persist();
  }

  /// Delete a photo record
  static Future<void> deletePhoto(String id) async {
    final list = photosNotifier.value.where((p) => p.id != id).toList();
    photosNotifier.value = list;
    await _persist();
  }

  static Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = photosNotifier.value.map((p) => p.toJson()).toList();
      await prefs.setString(_storageKey, jsonEncode(jsonList));
    } catch (e) {
      debugPrint('ProgressPhotoService._persist error: $e');
    }
  }
}
