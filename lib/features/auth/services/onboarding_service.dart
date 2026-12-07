import 'dart:convert';
import 'package:fitnessapp/core/auth/user_scope.dart';
import 'package:fitnessapp/features/inbody/services/inbody_service.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingProfile {
  final String goal;
  final String level;
  final List<String> weekDays;
  final String trainingStyle;
  final String scanChoice;
  final String massUnit;
  final String lengthUnit;
  final String distanceUnit;
  final String gender;
  final double? weightKg;
  final double? heightCm;
  final bool healthConnectLater;
  final String branch;
  final bool completed;

  const OnboardingProfile({
    this.goal = '',
    this.level = '',
    this.weekDays = const [],
    this.trainingStyle = '',
    this.scanChoice = '',
    this.massUnit = 'kg',
    this.lengthUnit = 'cm',
    this.distanceUnit = 'km',
    this.gender = '',
    this.weightKg,
    this.heightCm,
    this.healthConnectLater = false,
    this.branch = '',
    this.completed = false,
  });

  OnboardingProfile copyWith({
    String? goal,
    String? level,
    List<String>? weekDays,
    String? trainingStyle,
    String? scanChoice,
    String? massUnit,
    String? lengthUnit,
    String? distanceUnit,
    String? gender,
    double? weightKg,
    double? heightCm,
    bool? healthConnectLater,
    String? branch,
    bool? completed,
  }) {
    return OnboardingProfile(
      goal: goal ?? this.goal,
      level: level ?? this.level,
      weekDays: weekDays ?? this.weekDays,
      trainingStyle: trainingStyle ?? this.trainingStyle,
      scanChoice: scanChoice ?? this.scanChoice,
      massUnit: massUnit ?? this.massUnit,
      lengthUnit: lengthUnit ?? this.lengthUnit,
      distanceUnit: distanceUnit ?? this.distanceUnit,
      gender: gender ?? this.gender,
      weightKg: weightKg ?? this.weightKg,
      heightCm: heightCm ?? this.heightCm,
      healthConnectLater: healthConnectLater ?? this.healthConnectLater,
      branch: branch ?? this.branch,
      completed: completed ?? this.completed,
    );
  }

  Map<String, dynamic> toJson() => {
        'goal': goal,
        'level': level,
        'weekDays': weekDays,
        'trainingStyle': trainingStyle,
        'scanChoice': scanChoice,
        'massUnit': massUnit,
        'lengthUnit': lengthUnit,
        'distanceUnit': distanceUnit,
        'gender': gender,
        'weightKg': weightKg,
        'heightCm': heightCm,
        'healthConnectLater': healthConnectLater,
        'branch': branch,
        'completed': completed,
      };

  factory OnboardingProfile.fromJson(Map<String, dynamic> m) => OnboardingProfile(
        goal: m['goal']?.toString() ?? '',
        level: m['level']?.toString() ?? '',
        weekDays: List<String>.from((m['weekDays'] as List?) ?? const []),
        trainingStyle: m['trainingStyle']?.toString() ?? '',
        scanChoice: m['scanChoice']?.toString() ?? '',
        massUnit: m['massUnit']?.toString() ?? 'kg',
        lengthUnit: m['lengthUnit']?.toString() ?? 'cm',
        distanceUnit: m['distanceUnit']?.toString() ?? 'km',
        gender: m['gender']?.toString() ?? '',
        weightKg: (m['weightKg'] as num?)?.toDouble(),
        heightCm: (m['heightCm'] as num?)?.toDouble(),
        healthConnectLater: m['healthConnectLater'] == true,
        branch: m['branch']?.toString() ?? '',
        completed: m['completed'] == true,
      );
}

class OnboardingService {
  static const String _storageKey = 'u45_onboarding_v1';

  static final ValueNotifier<OnboardingProfile> profileNotifier =
      ValueNotifier<OnboardingProfile>(const OnboardingProfile());

  static Future<void> reloadForCurrentUser() async {
    profileNotifier.value = const OnboardingProfile();
    await initialize();
  }

  static Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(UserScope.scopedKey(_storageKey));
      if (raw != null && raw.isNotEmpty) {
        profileNotifier.value = OnboardingProfile.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
      }
    } catch (e) {
      debugPrint('OnboardingService.initialize error: $e');
    }
  }

  static Future<void> saveDraft(OnboardingProfile profile) async {
    profileNotifier.value = profile;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        UserScope.scopedKey(_storageKey),
        jsonEncode(profile.toJson()),
      );
    } catch (e) {
      debugPrint('OnboardingService.saveDraft error: $e');
    }
  }

  static Future<void> completeOnboarding(OnboardingProfile profile) async {
    final completed = profile.copyWith(completed: true);
    await saveDraft(completed);
    if (completed.weightKg != null) {
      final cur = InbodyService.current;
      await InbodyService.logScan(
        weight: completed.weightKg!,
        bodyFatPercent: cur.bodyFatPercent,
        muscleMass: cur.muscleMass,
        waterContent: cur.waterContent,
        skeletalMass: cur.skeletalMass,
        source: 'onboarding',
      );
    }
  }
}
