import 'package:fitnessapp/features/inbody/models/inbody_ai_summary.dart';
import 'package:fitnessapp/features/inbody/models/inbody_record.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class InBodyAiService {
  static final Map<String, InBodyAiSummary> _cache = {};

  static SupabaseClient? get _client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  static String _cacheKey(InBodyRecord current, InBodyRecord? previous) {
    final prevTs = previous?.createdAt.toIso8601String() ?? 'none';
    return '${current.createdAt.toIso8601String()}_${current.weight}_${current.bodyFatPercent}_${current.muscleMass}_$prevTs';
  }

  static InBodyAiSummary? getCached(
    InBodyRecord current, {
    InBodyRecord? previous,
  }) {
    return _cache[_cacheKey(current, previous)];
  }

  static Future<InBodyAiSummary> summarizeReport({
    required InBodyRecord current,
    InBodyRecord? previous,
    bool forceRefresh = false,
  }) async {
    final key = _cacheKey(current, previous);
    if (!forceRefresh && _cache.containsKey(key)) {
      return _cache[key]!;
    }

    if (_client != null) {
      try {
        final res = await _client!.functions.invoke(
          'inbody-ai-summary',
          body: {
            'current': current.toJson(),
            if (previous != null) 'previous': previous.toJson(),
          },
        );
        final data = res.data;
        if (data is Map && data['headline'] != null) {
          final summary = InBodyAiSummary.fromJson(
            Map<String, dynamic>.from(data),
            isAiGenerated: data['isAiGenerated'] != false,
          );
          _cache[key] = summary;
          return summary;
        }
      } catch (e) {
        debugPrint('InBodyAiService edge fallback: $e');
      }
    }

    final local = buildLocalSummary(current: current, previous: previous);
    _cache[key] = local;
    return local;
  }

  /// Deterministic on-device analyzer used when offline or Edge Function is unconfigured.
  static InBodyAiSummary buildLocalSummary({
    required InBodyRecord current,
    InBodyRecord? previous,
  }) {
    final fatDelta = previous != null
        ? current.bodyFatPercent - previous.bodyFatPercent
        : null;
    final muscleDelta =
        previous != null ? current.muscleMass - previous.muscleMass : null;
    final weightDelta =
        previous != null ? current.weight - previous.weight : null;

    final fatToGoal = current.bodyFatPercent - current.targetBodyFat;
    final muscleToGoal = current.targetMuscle - current.muscleMass;

    String scoreLabel;
    if (fatToGoal <= 1.0 && muscleToGoal <= 1.0) {
      scoreLabel = 'Goal Zone';
    } else if (fatDelta != null &&
        muscleDelta != null &&
        fatDelta < 0 &&
        muscleDelta >= 0) {
      scoreLabel = 'Recomp Progress';
    } else if (fatToGoal > 5.0 || (current.visceralFatLevel ?? 0) >= 10) {
      scoreLabel = 'Needs Focus';
    } else {
      scoreLabel = 'Steady Progress';
    }

    final headlineBuffer = StringBuffer();
    if (previous != null && fatDelta != null && muscleDelta != null) {
      final fatDir = fatDelta <= 0 ? 'down' : 'up';
      final muscleDir = muscleDelta >= 0 ? 'up' : 'down';
      headlineBuffer.write(
        'Since your last scan, body fat is $fatDir ${fatDelta.abs().toStringAsFixed(1)}% and muscle mass is $muscleDir ${muscleDelta.abs().toStringAsFixed(1)} kg.',
      );
    } else {
      headlineBuffer.write(
        'At ${current.weight.toStringAsFixed(1)} kg with ${current.bodyFatPercent.toStringAsFixed(1)}% body fat and ${current.muscleMass.toStringAsFixed(1)} kg muscle, your estimated BMR is ${current.bmrKcal} kcal/day.',
      );
    }

    final strengths = <String>[];
    if (current.waterContent >= 55.0) {
      strengths.add(
        'Hydration is solid at ${current.waterContent.toStringAsFixed(1)}% body water, supporting recovery and performance.',
      );
    }
    if (muscleDelta != null && muscleDelta > 0.1) {
      strengths.add(
        'Added +${muscleDelta.toStringAsFixed(1)} kg of muscle mass since your previous scan.',
      );
    } else if (current.muscleMass >= current.targetMuscle * 0.9) {
      strengths.add(
        'Muscle mass (${current.muscleMass.toStringAsFixed(1)} kg) is within 10% of your ${current.targetMuscle.toStringAsFixed(1)} kg target.',
      );
    }
    if (fatDelta != null && fatDelta < -0.2) {
      strengths.add(
        'Body fat dropped by ${fatDelta.abs().toStringAsFixed(1)}% while preserving lean tissue.',
      );
    }
    if (strengths.isEmpty) {
      strengths.add(
        'Lean body mass stands at ${current.leanBodyMassKg.toStringAsFixed(1)} kg (${((current.leanBodyMassKg / current.weight) * 100).toStringAsFixed(0)}% of total weight).',
      );
    }

    final focusAreas = <String>[];
    if (fatToGoal > 0.5) {
      focusAreas.add(
        'Body fat is ${fatToGoal.toStringAsFixed(1)}% above your ${current.targetBodyFat.toStringAsFixed(1)}% target (${(current.weight * fatToGoal / 100).toStringAsFixed(1)} kg fat mass to trim).',
      );
    }
    if (muscleToGoal > 0.5) {
      focusAreas.add(
        '${muscleToGoal.toStringAsFixed(1)} kg of lean muscle gain needed to reach your ${current.targetMuscle.toStringAsFixed(1)} kg goal.',
      );
    }
    if (current.waterContent < 52.0) {
      focusAreas.add(
        'Body water (${current.waterContent.toStringAsFixed(1)}%) is slightly low — aim for consistent daily hydration.',
      );
    }
    if ((current.visceralFatLevel ?? 0) >= 10) {
      focusAreas.add(
        'Visceral fat level (${current.visceralFatLevel}) is elevated; prioritize Zone 2 cardio and fiber-rich meals.',
      );
    }
    if (focusAreas.isEmpty) {
      focusAreas.add(
        'Maintain current lean mass while fine-tuning conditioning over the next ${current.targetWeeks} weeks.',
      );
    }

    final bmr = current.bmrKcal ?? 1650;
    final proteinTarget = (current.leanBodyMassKg * 2.0).round();
    final actionPlan = <String>[
      'Hit ~$proteinTarget g protein daily with a ${(bmr + 250)} kcal target on training days to support lean mass.',
      'Complete 3–4 progressive resistance sessions/week plus 2x 25-min Zone 2 conditioning blocks.',
      'Drink ${((current.weight * 0.035)).toStringAsFixed(1)} L water daily and re-scan in 3–4 weeks at the same time of day.',
    ];

    if (weightDelta != null && weightDelta.abs() > 0.1 && strengths.length < 3) {
      strengths.add(
        'Tracked weight shift of ${weightDelta >= 0 ? '+' : ''}${weightDelta.toStringAsFixed(1)} kg gives clear trend visibility.',
      );
    }

    return InBodyAiSummary(
      headline: headlineBuffer.toString(),
      overallScoreLabel: scoreLabel,
      strengths: strengths.take(3).toList(),
      focusAreas: focusAreas.take(3).toList(),
      actionPlan: actionPlan,
      generatedAt: DateTime.now(),
      isAiGenerated: false,
    );
  }
}
