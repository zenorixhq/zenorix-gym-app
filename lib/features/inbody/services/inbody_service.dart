import 'dart:convert';
import 'package:fitnessapp/core/sync/gym_sync_service.dart';
import 'package:fitnessapp/features/inbody/models/inbody_record.dart';
import 'package:fitnessapp/features/profile/services/user_profile_service.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class InbodyService {
  static SupabaseClient? get _client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }
  static const String _storageKey = 'u45_latest_inbody_scan';
  static const String _historyKey = 'u45_inbody_history_scans';
  static const String _memberGoalsKey = 'u45_member_physique_goals_v1';
  static bool _syncRegistered = false;

  /// Reactive notifier holding the member's most recent InBody scan composition
  static final ValueNotifier<InBodyRecord> latestRecordNotifier =
      ValueNotifier<InBodyRecord>(InBodyRecord.initial());

  /// Reactive list of all past InBody scan records
  static final ValueNotifier<List<InBodyRecord>> scanHistoryNotifier =
      ValueNotifier<List<InBodyRecord>>([InBodyRecord.initial()]);

  /// Per-member goal physique records (for trainer view of non-primary members)
  static final ValueNotifier<Map<int, InBodyRecord>> memberGoalsNotifier =
      ValueNotifier<Map<int, InBodyRecord>>({});

  static InBodyRecord get current => latestRecordNotifier.value;

  static bool _isPrimaryClient(CoachMember member) {
    if (member.id == 0) return true;
    final profile = UserProfileService.currentProfile;
    if (!profile.isTrainer && !profile.isAdmin) {
      final pName = profile.fullName.trim().toLowerCase();
      if (pName.isNotEmpty && member.name.trim().toLowerCase() == pName) {
        return true;
      }
    }
    return false;
  }

  /// Returns the Goal Physique record for a given CoachMember
  static InBodyRecord getGoalRecordForMember(CoachMember member) {
    if (_isPrimaryClient(member)) {
      return latestRecordNotifier.value;
    }
    final existing = memberGoalsNotifier.value[member.id];
    if (existing != null) return existing;
    final base = InBodyRecord.initial();
    return base.copyWith(
      bodyFatPercent: member.bodyFat > 0 ? member.bodyFat.toDouble() : base.bodyFatPercent,
      muscleMass: member.muscleMass > 0 ? member.muscleMass.toDouble() : base.muscleMass,
    );
  }

  /// Initialize and load cached scan from local storage and cloud
  static Future<void> initialize() async {
    if (!_syncRegistered) {
      _syncRegistered = true;
      GymSyncService.registerModule(
        key: 'inbody_goals',
        exporter: () => {
          'latest': latestRecordNotifier.value.toJson(),
          'memberGoals': memberGoalsNotifier.value.map(
            (k, v) => MapEntry(k.toString(), v.toJson()),
          ),
        },
        importer: (data) async {
          if (data is Map) {
            if (data['latest'] is Map) {
              latestRecordNotifier.value = InBodyRecord.fromJson(
                Map<String, dynamic>.from(data['latest'] as Map),
              );
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString(
                _storageKey,
                jsonEncode(latestRecordNotifier.value.toJson()),
              );
            }
            if (data['memberGoals'] is Map) {
              final map = <int, InBodyRecord>{};
              (data['memberGoals'] as Map).forEach((k, v) {
                final id = int.tryParse(k.toString());
                if (id != null && v is Map) {
                  map[id] = InBodyRecord.fromJson(Map<String, dynamic>.from(v));
                }
              });
              memberGoalsNotifier.value = map;
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString(
                _memberGoalsKey,
                jsonEncode(map.map((k, v) => MapEntry(k.toString(), v.toJson()))),
              );
            }
          }
        },
      );
      GymSyncService.registerHandler(reloadFromPrefs);
    }
    await _loadFromLocal();
    fetchLatestInBody();
  }

  static Future<void> reloadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      await _loadFromLocal();
    } catch (e) {
      debugPrint('InbodyService.reloadFromPrefs notice: $e');
    }
  }

  /// Fast-load cached record from SharedPreferences & Auth metadata
  static Future<void> _loadFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedJson = prefs.getString(_storageKey);
      if (cachedJson != null && cachedJson.isNotEmpty) {
        final map = jsonDecode(cachedJson) as Map<String, dynamic>;
        latestRecordNotifier.value = InBodyRecord.fromJson(map);
        debugPrint('InbodyService: Loaded cached scan from SharedPreferences');
      }

      final cachedHistory = prefs.getStringList(_historyKey);
      if (cachedHistory != null && cachedHistory.isNotEmpty) {
        final historyList = cachedHistory
            .map((item) =>
                InBodyRecord.fromJson(jsonDecode(item) as Map<String, dynamic>))
            .toList();
        if (historyList.isNotEmpty) {
          scanHistoryNotifier.value = historyList;
        }
      }

      final cachedMemberGoals = prefs.getString(_memberGoalsKey);
      if (cachedMemberGoals != null && cachedMemberGoals.isNotEmpty) {
        final decoded = jsonDecode(cachedMemberGoals);
        if (decoded is Map) {
          final map = <int, InBodyRecord>{};
          decoded.forEach((k, v) {
            final id = int.tryParse(k.toString());
            if (id != null && v is Map) {
              map[id] = InBodyRecord.fromJson(Map<String, dynamic>.from(v));
            }
          });
          memberGoalsNotifier.value = map;
        }
      }
    } catch (e) {
      debugPrint('InbodyService._loadFromLocal error: $e');
    }

    // Also check Supabase Auth metadata cache
    try {
      final user = _client?.auth.currentUser;
      if (user != null) {
        final metaScan = user.userMetadata?['latest_inbody'];
        if (metaScan != null) {
          final map = metaScan is String ? jsonDecode(metaScan) : metaScan;
          latestRecordNotifier.value =
              InBodyRecord.fromJson(Map<String, dynamic>.from(map as Map));
        }
      }
    } catch (_) {}
  }

  /// Fetch the latest InBody measurements from local cache & Supabase
  static Future<InBodyRecord> fetchLatestInBody() async {
    await _loadFromLocal();

    try {
      final client = _client;
      final user = client?.auth.currentUser;
      if (user == null || client == null) {
        return latestRecordNotifier.value;
      }

      final response = await client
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

        // Persist to local storage
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_storageKey, jsonEncode(list.first.toJson()));
          final historyJsonList =
              list.map((r) => jsonEncode(r.toJson())).toList();
          await prefs.setStringList(_historyKey, historyJsonList);
        } catch (_) {}
      }

      return latestRecordNotifier.value;
    } catch (e) {
      debugPrint('InbodyService.fetchLatestInBody remote notice (using local state): $e');
      return latestRecordNotifier.value;
    }
  }

  /// Logs a new InBody scan result to SharedPreferences, Auth metadata, and Supabase cloud
  static Future<bool> logScan({
    required double weight,
    required double bodyFatPercent,
    required double muscleMass,
    required double waterContent,
    required double skeletalMass,
    double? targetWeight,
    double? targetBodyFat,
    double? targetMuscle,
    int? targetWeeks,
  }) async {
    final cur = latestRecordNotifier.value;
    final newRecord = InBodyRecord(
      weight: weight,
      bodyFatPercent: bodyFatPercent,
      muscleMass: muscleMass,
      waterContent: waterContent,
      skeletalMass: skeletalMass,
      targetWeight: targetWeight ?? cur.targetWeight,
      targetBodyFat: targetBodyFat ?? cur.targetBodyFat,
      targetMuscle: targetMuscle ?? cur.targetMuscle,
      targetWeeks: targetWeeks ?? cur.targetWeeks,
      createdAt: DateTime.now(),
    );

    // 1. Update reactive state immediately for instant UI response
    latestRecordNotifier.value = newRecord;
    final updatedList = List<InBodyRecord>.from(scanHistoryNotifier.value);
    updatedList.insert(0, newRecord);
    scanHistoryNotifier.value = updatedList;

    // 2. Persist to SharedPreferences (survives page refreshes and browser restarts)
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(newRecord.toJson()));
      final historyJsonList =
          updatedList.map((r) => jsonEncode(r.toJson())).toList();
      await prefs.setStringList(_historyKey, historyJsonList);
      debugPrint('InbodyService: Successfully persisted scan to local SharedPreferences');
    } catch (e) {
      debugPrint('InbodyService SharedPreferences save error: $e');
    }

    // 3. Persist to Supabase Auth metadata & inbody_logs table in background
    _syncScanToSupabase(newRecord).catchError((e) {
      debugPrint('InbodyService._syncScanToSupabase background error: $e');
    });

    return true;
  }

  /// Non-blocking background sync for InBody scans with tight timeouts
  static Future<void> _syncScanToSupabase(InBodyRecord newRecord) async {
    try {
      final client = _client;
      final user = client?.auth.currentUser;
      if (user == null || client == null) return;

      // 1. Auth metadata cache (3s timeout)
      try {
        await client.auth
            .updateUser(UserAttributes(data: {
              'latest_inbody': newRecord.toJson(),
            }))
            .timeout(const Duration(seconds: 3));
      } catch (_) {}

      // 2. inbody_logs table (3s timeout)
      try {
        final payload = {
          'user_id': user.id,
          'weight': newRecord.weight,
          'body_fat_percent': newRecord.bodyFatPercent,
          'muscle_mass': newRecord.muscleMass,
          'water_content': newRecord.waterContent,
          'skeletal_mass': newRecord.skeletalMass,
          'target_weight': newRecord.targetWeight,
          'target_body_fat': newRecord.targetBodyFat,
          'target_muscle': newRecord.targetMuscle,
          'target_weeks': newRecord.targetWeeks,
          'created_at': DateTime.now().toUtc().toIso8601String(),
        };

        await client.from('inbody_logs').insert(payload).timeout(const Duration(seconds: 3));
        debugPrint('InbodyService: Successfully saved InBody scan to Supabase inbody_logs');
      } catch (e) {
        debugPrint('InbodyService inbody_logs insert notice: $e');
      }
    } catch (e) {
      debugPrint('InbodyService._syncScanToSupabase notice: $e');
    }
  }

  /// Updates and persists custom goal physique targets
  static Future<bool> updatePhysiqueGoals({
    required double targetWeight,
    required double targetBodyFat,
    required double targetMuscle,
    required int targetWeeks,
  }) async {
    final updated = latestRecordNotifier.value.copyWith(
      targetWeight: targetWeight,
      targetBodyFat: targetBodyFat,
      targetMuscle: targetMuscle,
      targetWeeks: targetWeeks,
    );

    // 1. Reactive state
    latestRecordNotifier.value = updated;
    if (scanHistoryNotifier.value.isNotEmpty) {
      final list = List<InBodyRecord>.from(scanHistoryNotifier.value);
      list[0] = list[0].copyWith(
        targetWeight: targetWeight,
        targetBodyFat: targetBodyFat,
        targetMuscle: targetMuscle,
        targetWeeks: targetWeeks,
      );
      scanHistoryNotifier.value = list;
    }

    // 2. Persist to SharedPreferences
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(updated.toJson()));
      if (scanHistoryNotifier.value.isNotEmpty) {
        final historyJsonList =
            scanHistoryNotifier.value.map((r) => jsonEncode(r.toJson())).toList();
        await prefs.setStringList(_historyKey, historyJsonList);
      }
      debugPrint('InbodyService: Physique goals saved to SharedPreferences');
    } catch (e) {
      debugPrint('InbodyService SharedPreferences save error: $e');
    }

    // 3. Persist to Supabase in background
    _syncGoalsToSupabase(updated).catchError((e) {
      debugPrint('InbodyService._syncGoalsToSupabase background error: $e');
    });

    await GymSyncService.broadcast('inbody_goals_updated');
    return true;
  }

  /// Updates physique goals for a specific CoachMember (from Trainer view)
  static Future<bool> updateMemberPhysiqueGoals({
    required CoachMember member,
    required double targetWeight,
    required double targetBodyFat,
    required double targetMuscle,
    required int targetWeeks,
  }) async {
    if (_isPrimaryClient(member)) {
      return updatePhysiqueGoals(
        targetWeight: targetWeight,
        targetBodyFat: targetBodyFat,
        targetMuscle: targetMuscle,
        targetWeeks: targetWeeks,
      );
    }

    final current = getGoalRecordForMember(member);
    final updated = current.copyWith(
      targetWeight: targetWeight,
      targetBodyFat: targetBodyFat,
      targetMuscle: targetMuscle,
      targetWeeks: targetWeeks,
    );

    final nextMap = Map<int, InBodyRecord>.from(memberGoalsNotifier.value);
    nextMap[member.id] = updated;
    memberGoalsNotifier.value = nextMap;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _memberGoalsKey,
        jsonEncode(nextMap.map((k, v) => MapEntry(k.toString(), v.toJson()))),
      );
    } catch (e) {
      debugPrint('InbodyService.updateMemberPhysiqueGoals prefs error: $e');
    }

    await GymSyncService.broadcast('inbody_goals_updated');
    return true;
  }

  /// Non-blocking background sync for physique goals with tight timeouts
  static Future<void> _syncGoalsToSupabase(InBodyRecord updated) async {
    try {
      final client = _client;
      final user = client?.auth.currentUser;
      if (user == null || client == null) return;

      try {
        await client.auth
            .updateUser(UserAttributes(data: {
              'latest_inbody': updated.toJson(),
            }))
            .timeout(const Duration(seconds: 3));
      } catch (_) {}

      try {
        await client
            .from('inbody_logs')
            .update({
              'target_weight': updated.targetWeight,
              'target_body_fat': updated.targetBodyFat,
              'target_muscle': updated.targetMuscle,
              'target_weeks': updated.targetWeeks,
            })
            .eq('user_id', user.id)
            .timeout(const Duration(seconds: 3));
      } catch (_) {}
    } catch (e) {
      debugPrint('InbodyService._syncGoalsToSupabase notice: $e');
    }
  }
}
