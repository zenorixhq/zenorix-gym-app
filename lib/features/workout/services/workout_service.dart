import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class WorkoutService {
  static final SupabaseClient _client = Supabase.instance.client;

  /// Saves a completed workout session to the user's cloud account
  static Future<bool> saveWorkoutLog({
    required String title,
    required int caloriesBurnt,
    required int durationMinutes,
    required int exercisesCompleted,
    String? personalRecord,
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        debugPrint('WorkoutService: No user logged in');
        return false;
      }

      await _client.from('workout_logs').insert({
        'user_id': user.id,
        'title': title,
        'calories_burnt': caloriesBurnt,
        'duration_minutes': durationMinutes,
        'exercises_completed': exercisesCompleted,
        'personal_record': personalRecord,
        'created_at': DateTime.now().toIso8601String(),
      });

      debugPrint('WorkoutService: Workout logged successfully to Supabase');
      return true;
    } catch (e) {
      debugPrint('WorkoutService error saving workout: $e');
      return false;
    }
  }

  /// Fetches recent workout logs for the authenticated user
  static Future<List<Map<String, dynamic>>> fetchRecentWorkouts({
    int limit = 10,
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) return [];

      final data = await _client
          .from('workout_logs')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(limit);

      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      debugPrint('WorkoutService error fetching workouts: $e');
      return [];
    }
  }

  /// Returns total count of completed workouts for the user
  static Future<int> fetchTotalWorkoutsCount() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) return 0;

      final data = await _client
          .from('workout_logs')
          .select('id')
          .eq('user_id', user.id);

      return (data as List).length;
    } catch (e) {
      debugPrint('WorkoutService error fetching count: $e');
      return 0;
    }
  }
}
