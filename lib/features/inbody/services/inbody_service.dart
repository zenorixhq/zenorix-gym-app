import 'package:fitnessapp/features/inbody/models/inbody_record.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class InbodyService {
  static final SupabaseClient _client = Supabase.instance.client;

  /// Reactive notifier holding the member's most recent InBody scan composition
  static final ValueNotifier<InBodyRecord> latestRecordNotifier =
      ValueNotifier<InBodyRecord>(InBodyRecord.initial());

  /// Reactive list of all past InBody scan records
  static final ValueNotifier<List<InBodyRecord>> scanHistoryNotifier =
      ValueNotifier<List<InBodyRecord>>([InBodyRecord.initial()]);

  static InBodyRecord get current => latestRecordNotifier.value;

  /// Fetch the latest InBody measurements from Supabase
  static Future<InBodyRecord> fetchLatestInBody() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        return latestRecordNotifier.value;
      }

      final response = await _client
          .from('inbody_logs')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(10);

      final list = (response as List)
          .map((item) => InBodyRecord.fromJson(item as Map<String, dynamic>))
          .toList();

      if (list.isNotEmpty) {
        latestRecordNotifier.value = list.first;
        scanHistoryNotifier.value = list;
      }

      return latestRecordNotifier.value;
    } catch (e) {
      debugPrint('InbodyService.fetchLatestInBody notice (using local state): $e');
      return latestRecordNotifier.value;
    }
  }

  /// Logs a new InBody scan result to the Supabase cloud database
  static Future<bool> logScan({
    required double weight,
    required double bodyFatPercent,
    required double muscleMass,
    required double waterContent,
    required double skeletalMass,
    double targetWeight = 75.0,
    double targetBodyFat = 18.0,
    double targetMuscle = 38.5,
  }) async {
    final newRecord = InBodyRecord(
      weight: weight,
      bodyFatPercent: bodyFatPercent,
      muscleMass: muscleMass,
      waterContent: waterContent,
      skeletalMass: skeletalMass,
      targetWeight: targetWeight,
      targetBodyFat: targetBodyFat,
      targetMuscle: targetMuscle,
      createdAt: DateTime.now(),
    );

    // Update UI reactively immediately
    latestRecordNotifier.value = newRecord;
    final updatedList = List<InBodyRecord>.from(scanHistoryNotifier.value);
    updatedList.insert(0, newRecord);
    scanHistoryNotifier.value = updatedList;

    try {
      final user = _client.auth.currentUser;
      if (user != null) {
        final payload = {
          'user_id': user.id,
          'weight': weight,
          'body_fat_percent': bodyFatPercent,
          'muscle_mass': muscleMass,
          'water_content': waterContent,
          'skeletal_mass': skeletalMass,
          'target_weight': targetWeight,
          'target_body_fat': targetBodyFat,
          'target_muscle': targetMuscle,
          'created_at': DateTime.now().toUtc().toIso8601String(),
        };

        await _client.from('inbody_logs').insert(payload);
        debugPrint('InbodyService: Successfully saved InBody scan to Supabase');
      }
      return true;
    } catch (e) {
      debugPrint('InbodyService.logScan remote sync notice (saved locally): $e');
      return true;
    }
  }
}
