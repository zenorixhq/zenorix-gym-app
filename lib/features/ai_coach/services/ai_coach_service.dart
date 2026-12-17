import 'dart:convert';
import 'package:fitnessapp/features/ai_coach/services/ai_action_dispatcher.dart';
import 'package:fitnessapp/features/inbody/services/inbody_service.dart';
import 'package:fitnessapp/features/nutrition/services/nutrition_service.dart';
import 'package:fitnessapp/features/workout/services/workout_service.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AiCoachResponse {
  final String reply;
  final String mood; // 'idle' | 'celebrating'
  final AiActionResult? receipt;
  final bool isLiveAi;

  const AiCoachResponse({
    required this.reply,
    this.mood = 'idle',
    this.receipt,
    this.isLiveAi = false,
  });
}

class AiCoachService {
  static Future<AiCoachResponse> ask(String prompt) async {
    final inbody = InbodyService.latestRecordNotifier.value;
    final nutrition = NutritionService.todayTotalsNotifier.value;
    final workoutsCount = WorkoutService.totalWorkoutsCountNotifier.value;

    final contextPayload = {
      'weight_kg': inbody.weight,
      'body_fat_pct': inbody.bodyFatPercent,
      'muscle_mass_kg': inbody.muscleMass,
      'today_calories': (nutrition['calories'] ?? 0).round(),
      'today_protein_g': (nutrition['protein'] ?? 0).round(),
      'logged_workouts': workoutsCount,
    };

    try {
      final res = await Supabase.instance.client.functions.invoke(
        'ai-coach',
        body: {'message': prompt, 'context': contextPayload},
      );
      dynamic rawData = res.data;
      if (rawData is String) {
        try {
          rawData = jsonDecode(rawData);
        } catch (_) {}
      }
      if (rawData is Map && rawData['reply'] != null) {
        final actionMap = rawData['action'] is Map
            ? Map<String, dynamic>.from(rawData['action'] as Map)
            : null;
        final receipt = await AiActionDispatcher.execute(actionMap);
        return AiCoachResponse(
          reply: rawData['reply'].toString(),
          mood: rawData['mood']?.toString() ??
              (receipt != null ? 'celebrating' : 'idle'),
          receipt: receipt,
          isLiveAi: true,
        );
      }
      debugPrint('AiCoachService unexpected response (${res.status}): $rawData');
    } catch (e) {
      debugPrint('AiCoachService edge fallback: $e');
    }

    return _localFallback(prompt, contextPayload);
  }

  static Future<AiCoachResponse> _localFallback(
    String prompt,
    Map<String, dynamic> ctx,
  ) async {
    final lower = prompt.toLowerCase();

    if (lower.contains('workout') ||
        lower.contains('push') ||
        lower.contains('pull') ||
        lower.contains('leg')) {
      final isPush = lower.contains('push');
      final isLegs = lower.contains('leg');
      final split = isPush ? 'Push' : (isLegs ? 'Legs' : 'Pull');
      final minsMatch = RegExp(r'(\d+)\s*(min|m\b)').firstMatch(lower);
      final mins = minsMatch != null ? int.tryParse(minsMatch.group(1)!) ?? 40 : 40;
      final compact = mins <= 20;

      final exercises = isPush
          ? [
              {'title': 'Push-Ups / Bench Press', 'sets': compact ? '3' : '4', 'reps': '10-12', 'weight': '40 kg', 'muscle': 'Chest'},
              {'title': 'Dumbbell Shoulder Press', 'sets': '3', 'reps': '10', 'weight': '15 kg', 'muscle': 'Shoulders'},
              if (!compact) {'title': 'Incline Dumbbell Fly', 'sets': '3', 'reps': '12', 'weight': '12 kg', 'muscle': 'Chest'},
              {'title': 'Rope Tricep Pushdowns', 'sets': '3', 'reps': '12-15', 'weight': '20 kg', 'muscle': 'Triceps'},
            ]
          : (isLegs
              ? [
                  {'title': 'Goblet / Barbell Squat', 'sets': compact ? '3' : '4', 'reps': '8-10', 'weight': '50 kg', 'muscle': 'Quads'},
                  {'title': 'Romanian Deadlift', 'sets': '3', 'reps': '10', 'weight': '50 kg', 'muscle': 'Hamstrings'},
                  if (!compact) {'title': 'Walking Lunges', 'sets': '3', 'reps': '12', 'weight': '12 kg', 'muscle': 'Glutes'},
                  {'title': 'Standing Calf Raises', 'sets': '3', 'reps': '15', 'weight': '30 kg', 'muscle': 'Calves'},
                ]
              : [
                  {'title': 'Lat Pulldown', 'sets': compact ? '3' : '4', 'reps': '10-12', 'weight': '45 kg', 'muscle': 'Back'},
                  {'title': 'Chest-Supported Row', 'sets': '3', 'reps': '10', 'weight': '40 kg', 'muscle': 'Back'},
                  if (!compact) {'title': 'Face Pulls', 'sets': '3', 'reps': '15', 'weight': '15 kg', 'muscle': 'Rear Delts'},
                  {'title': 'Incline Dumbbell Curl', 'sets': '3', 'reps': '12', 'weight': '10 kg', 'muscle': 'Biceps'},
                ]);

      final receipt = await AiActionDispatcher.execute({
        'type': 'create_routine',
        'title': '${mins}m $split Workout',
        'exercises': exercises,
      });
      return AiCoachResponse(
        reply: 'Built a $mins-minute $split workout and saved it to your routines.',
        mood: 'celebrating',
        receipt: receipt,
        isLiveAi: false,
      );
    }

    if (lower.contains('egg')) {
      final qtyMatch = RegExp(r'(\d+)').firstMatch(lower);
      final qty = qtyMatch != null ? (int.tryParse(qtyMatch.group(1)!) ?? 1).clamp(1, 12) : 1;
      final cal = qty * 78;
      final protein = qty * 6.5;
      final fat = qty * 5.3;
      final label = qty == 1 ? '1 Boiled Egg' : '$qty Boiled Eggs';

      final receipt = await AiActionDispatcher.execute({
        'type': 'log_meal',
        'title': label,
        'calories': cal,
        'protein': protein,
        'carbs': qty * 0.6,
        'fat': fat,
        'mealType': 'breakfast',
      });
      return AiCoachResponse(
        reply: 'Logged $label ($cal kcal, ${protein.toStringAsFixed(1)} g protein) to today\'s breakfast.',
        mood: 'celebrating',
        receipt: receipt,
        isLiveAi: false,
      );
    }

    if (lower.contains('inbody') || lower.contains('body') || lower.contains('fat')) {
      return AiCoachResponse(
        reply:
            'Your latest scan is ${ctx['weight_kg']} kg with ${ctx['body_fat_pct']}% body fat and ${ctx['muscle_mass_kg']} kg skeletal muscle. Keep hitting ~${((ctx['weight_kg'] as num) * 1.8).round()} g protein daily.',
        mood: 'idle',
        isLiveAi: false,
      );
    }

    return AiCoachResponse(
      reply:
          'You\'ve logged ${ctx['today_calories']} kcal (${ctx['today_protein_g']} g protein) today across ${ctx['logged_workouts']} workouts. Ask me to build a workout or log a meal!',
      mood: 'idle',
      isLiveAi: false,
    );
  }
}
