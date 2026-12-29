import 'dart:convert';
import 'package:fitnessapp/core/sync/gym_sync_service.dart';
import 'package:fitnessapp/features/inbody/models/inbody_record.dart';
import 'package:fitnessapp/features/inbody/services/inbody_import_parser.dart';
import 'package:fitnessapp/features/profile/services/user_profile_service.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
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
  static const String _unmatchedKey = 'u45_inbody_unmatched_scans_v1';
  static bool _syncRegistered = false;
  static RealtimeChannel? _realtimeChannel;

  /// Reactive badge when a new scan arrives via machine sync / Realtime
  static final ValueNotifier<bool> hasNewSyncedScanNotifier =
      ValueNotifier<bool>(false);

  /// Unmatched machine scans waiting for Admin/Trainer assignment
  static final ValueNotifier<List<Map<String, dynamic>>> unmatchedScansNotifier =
      ValueNotifier<List<Map<String, dynamic>>>([]);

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
      }

      // Overlay authoritative goal physique targets from `inbody_scans`
      // (written by assigned trainers via updateMemberPhysiqueGoals)
      try {
        final scanRows = await client
            .from('inbody_scans')
            .select('target_weight, target_body_fat, target_muscle, target_weeks')
            .eq('user_id', user.id)
            .order('created_at', ascending: false)
            .limit(1);
        if (scanRows.isNotEmpty) {
          final s = scanRows.first;
          final cur = latestRecordNotifier.value;
          final tw = (s['target_weight'] as num?)?.toDouble();
          final tf = (s['target_body_fat'] as num?)?.toDouble();
          final tm = (s['target_muscle'] as num?)?.toDouble();
          final wk = (s['target_weeks'] as num?)?.toInt();
          if (tw != null || tf != null || tm != null || wk != null) {
            latestRecordNotifier.value = cur.copyWith(
              targetWeight: (tw != null && tw > 0) ? tw : cur.targetWeight,
              targetBodyFat: (tf != null && tf > 0) ? tf : cur.targetBodyFat,
              targetMuscle: (tm != null && tm > 0) ? tm : cur.targetMuscle,
              targetWeeks: (wk != null && wk > 0) ? wk : cur.targetWeeks,
            );
          }
        }
      } catch (_) {}

      // Persist latest resolved record to local storage
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          _storageKey,
          jsonEncode(latestRecordNotifier.value.toJson()),
        );
        if (list.isNotEmpty) {
          final historyJsonList =
              list.map((r) => jsonEncode(r.toJson())).toList();
          await prefs.setStringList(_historyKey, historyJsonList);
        }
      } catch (_) {}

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
    String source = 'manual',
    Map<String, dynamic> extraMetrics = const {},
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
      source: source,
      extraMetrics: extraMetrics,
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

    // Sync to Supabase public.inbody_scans so the client receives it in real time
    final client = _client;
    final currentUser = client?.auth.currentUser;
    if (client != null && currentUser != null) {
      try {
        String? memberUid;
        final caRows = await client
            .from('coach_assignments')
            .select('member_id')
            .eq('coach_id', currentUser.id)
            .ilike('member_name', member.name.trim())
            .eq('active', true)
            .limit(1);
        if (caRows.isNotEmpty) {
          memberUid = caRows.first['member_id']?.toString();
        }
        if (memberUid != null && memberUid.isNotEmpty) {
          final existing = await client
              .from('inbody_scans')
              .select('id')
              .eq('user_id', memberUid)
              .order('created_at', ascending: false)
              .limit(1);
          final goalPayload = {
            'target_weight': targetWeight,
            'target_body_fat': targetBodyFat,
            'target_muscle': targetMuscle,
            'target_weeks': targetWeeks,
          };
          if (existing.isNotEmpty) {
            await client
                .from('inbody_scans')
                .update(goalPayload)
                .eq('id', existing.first['id'])
                .timeout(const Duration(seconds: 4));
          } else {
            await client.from('inbody_scans').insert({
              'user_id': memberUid,
              'weight': updated.weight,
              'body_fat_percent': updated.bodyFatPercent,
              'muscle_mass': updated.muscleMass,
              ...goalPayload,
            }).timeout(const Duration(seconds: 4));
          }
        }
      } catch (e) {
        debugPrint('InbodyService.updateMemberPhysiqueGoals supabase sync notice: $e');
      }
    }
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

      final goalPayload = {
        'target_weight': updated.targetWeight,
        'target_body_fat': updated.targetBodyFat,
        'target_muscle': updated.targetMuscle,
        'target_weeks': updated.targetWeeks,
      };

      try {
        await client
            .from('inbody_scans')
            .update(goalPayload)
            .eq('user_id', user.id)
            .timeout(const Duration(seconds: 3));
      } catch (_) {}

      try {
        await client
            .from('inbody_logs')
            .update(goalPayload)
            .eq('user_id', user.id)
            .timeout(const Duration(seconds: 3));
      } catch (_) {}
    } catch (e) {
      debugPrint('InbodyService._syncGoalsToSupabase notice: $e');
    }
  }

  static void clearNewScanBadge() {
    hasNewSyncedScanNotifier.value = false;
  }

  /// Subscribes to Supabase Realtime `inbody_scans` for the current user.
  static void startRealtimeSync() {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null || _realtimeChannel != null) return;

    try {
      _realtimeChannel = client
          .channel('inbody_scans_${user.id}')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'inbody_scans',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'user_id',
              value: user.id,
            ),
            callback: (payload) async {
              final row = payload.newRecord;
              if (row.isEmpty) return;
              if (payload.eventType == PostgresChangeEvent.update) {
                final cur = latestRecordNotifier.value;
                final tw = (row['target_weight'] as num?)?.toDouble();
                final tf = (row['target_body_fat'] as num?)?.toDouble();
                final tm = (row['target_muscle'] as num?)?.toDouble();
                final wk = (row['target_weeks'] as num?)?.toInt();
                latestRecordNotifier.value = cur.copyWith(
                  targetWeight: (tw != null && tw > 0) ? tw : cur.targetWeight,
                  targetBodyFat: (tf != null && tf > 0) ? tf : cur.targetBodyFat,
                  targetMuscle: (tm != null && tm > 0) ? tm : cur.targetMuscle,
                  targetWeeks: (wk != null && wk > 0) ? wk : cur.targetWeeks,
                );
                return;
              }
              final rec = InBodyRecord.fromJson(row);
              latestRecordNotifier.value = rec;
              final next = [rec, ...scanHistoryNotifier.value];
              scanHistoryNotifier.value = next;
              hasNewSyncedScanNotifier.value = true;
              try {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString(_storageKey, jsonEncode(rec.toJson()));
                await prefs.setStringList(
                  _historyKey,
                  next.map((r) => jsonEncode(r.toJson())).toList(),
                );
              } catch (_) {}
            },
          )
          .subscribe();
    } catch (e) {
      debugPrint('InbodyService.startRealtimeSync notice: $e');
    }
  }

  /// Imports USB CSV rows exported from a standalone InBody machine.
  /// Matches rows against registered members; unmatched rows go to [unmatchedScansNotifier].
  static Future<({int matched, int unmatched})> importCsvForGym(
    String csvText,
  ) async {
    final rows = InbodyImportParser.parseCsvRows(csvText);
    if (rows.isEmpty) return (matched: 0, unmatched: 0);

    int matched = 0;
    int unmatched = 0;
    final nextUnmatched =
        List<Map<String, dynamic>>.from(unmatchedScansNotifier.value);
    final members = CoachStudioService.membersNotifier.value;
    final profile = UserProfileService.currentProfile;
    final primaryPhone = InbodyImportParser.normalizePhone(profile.phone);

    for (var i = 0; i < rows.length; i++) {
      final scan = rows[i];
      final scanPhone = InbodyImportParser.normalizePhone(scan.machineMemberId);
      final scanLower = scan.machineMemberId.trim().toLowerCase();
      final nameLower = (scan.memberName ?? '').trim().toLowerCase();

      CoachMember? matchedMember;
      for (final m in members) {
        final mName = m.name.trim().toLowerCase();
        if ((nameLower.isNotEmpty && mName == nameLower) ||
            (scanLower.isNotEmpty && mName == scanLower) ||
            (m.id == 0 &&
                scanPhone.isNotEmpty &&
                primaryPhone.isNotEmpty &&
                scanPhone == primaryPhone)) {
          matchedMember = m;
          break;
        }
      }

      if (matchedMember != null) {
        await _applyScanToMember(matchedMember, scan, source: 'usb_csv');
        matched++;
      } else {
        nextUnmatched.insert(0, {
          'id': 'unmatched_${DateTime.now().millisecondsSinceEpoch}_$i',
          'machine_member_id': scan.machineMemberId,
          'member_name': scan.memberName ?? 'Guest / Unknown',
          'weight': scan.weight ?? 0.0,
          'body_fat_percent': scan.bodyFatPercent ?? 0.0,
          'muscle_mass': scan.muscleMass ?? 0.0,
          'water_content': scan.waterContent ?? 58.0,
          'skeletal_mass': scan.skeletalMass ?? (scan.muscleMass ?? 30.0),
          'extra_metrics': scan.extraMetrics,
          'scanned_at': scan.scannedAt.toUtc().toIso8601String(),
          'source': 'usb_csv',
          'status': 'unmatched',
        });
        unmatched++;
      }
    }

    unmatchedScansNotifier.value = nextUnmatched;
    await _saveUnmatchedToLocal(nextUnmatched);
    return (matched: matched, unmatched: unmatched);
  }

  /// Assigns an unmatched machine scan to a specific member from Admin/Trainer UI.
  static Future<bool> assignUnmatchedScan(
    String scanId,
    CoachMember member,
  ) async {
    final list = List<Map<String, dynamic>>.from(unmatchedScansNotifier.value);
    final idx = list.indexWhere((s) => s['id']?.toString() == scanId);
    if (idx == -1) return false;

    final raw = list.removeAt(idx);
    final scan = ParsedInbodyScan(
      machineMemberId: raw['machine_member_id']?.toString() ?? '',
      memberName: raw['member_name']?.toString(),
      weight: (raw['weight'] as num?)?.toDouble(),
      bodyFatPercent: (raw['body_fat_percent'] as num?)?.toDouble(),
      muscleMass: (raw['muscle_mass'] as num?)?.toDouble(),
      waterContent: (raw['water_content'] as num?)?.toDouble(),
      skeletalMass: (raw['skeletal_mass'] as num?)?.toDouble(),
      extraMetrics: raw['extra_metrics'] is Map
          ? Map<String, dynamic>.from(raw['extra_metrics'] as Map)
          : const {},
      scannedAt: DateTime.tryParse(raw['scanned_at']?.toString() ?? '') ??
          DateTime.now(),
    );

    await _applyScanToMember(
      member,
      scan,
      source: raw['source']?.toString() ?? 'usb_csv',
    );
    unmatchedScansNotifier.value = list;
    await _saveUnmatchedToLocal(list);
    return true;
  }

  static Future<void> _applyScanToMember(
    CoachMember member,
    ParsedInbodyScan scan, {
    required String source,
  }) async {
    final cur = getGoalRecordForMember(member);
    final weight = scan.weight ?? cur.weight;
    final bodyFat = scan.bodyFatPercent ?? cur.bodyFatPercent;
    final muscle = scan.muscleMass ?? cur.muscleMass;
    final water = scan.waterContent ?? cur.waterContent;
    final skeletal = scan.skeletalMass ?? cur.skeletalMass;

    if (_isPrimaryClient(member)) {
      await logScan(
        weight: weight,
        bodyFatPercent: bodyFat,
        muscleMass: muscle,
        waterContent: water,
        skeletalMass: skeletal,
        source: source,
        extraMetrics: scan.extraMetrics,
      );
      hasNewSyncedScanNotifier.value = true;
    } else {
      final nextMap = Map<int, InBodyRecord>.from(memberGoalsNotifier.value);
      nextMap[member.id] = cur.copyWith(
        weight: weight,
        bodyFatPercent: bodyFat,
        muscleMass: muscle,
        waterContent: water,
        skeletalMass: skeletal,
        source: source,
        extraMetrics: scan.extraMetrics,
        createdAt: scan.scannedAt,
      );
      memberGoalsNotifier.value = nextMap;
    }
  }

  static Future<void> _saveUnmatchedToLocal(
    List<Map<String, dynamic>> list,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_unmatchedKey, jsonEncode(list));
    } catch (_) {}
  }

  /// Fetches available scan timestamps from LookinBody for a machine UserID or phone.
  static Future<List<String>> fetchMachineDatetimes({
    String? phone,
    String? machineUserId,
  }) async {
    if (_client == null) return const [];
    final digits = (phone ?? '')
        .replaceAll(RegExp(r'\D'), '')
        .replaceFirst(RegExp(r'^0+'), '');
    final mid = (machineUserId ?? '').trim();
    if (digits.isEmpty && mid.isEmpty) return const [];
    try {
      final res = await _client!.functions.invoke(
        'inbody-claim',
        body: {
          if (digits.isNotEmpty) 'phone': digits,
          if (mid.isNotEmpty) 'machineUserId': mid,
          'listOnly': true,
        },
      );
      final data = res.data;
      if (data is Map && data['datetimes'] is List) {
        return (data['datetimes'] as List).map((e) => e.toString()).toList();
      }
    } catch (e) {
      debugPrint('InbodyService.fetchMachineDatetimes notice: $e');
    }
    return const [];
  }

  /// Claims a pre-signup InBody scan by phone number or machineUserId (local unmatched queue -> Supabase inbody-claim -> demo sample fallback).
  static Future<InBodyRecord?> claimOrPullForPhone(
    String phone, {
    String? userId,
    String? machineUserId,
    String? datetimes,
  }) async {
    final digits = phone
        .replaceAll(RegExp(r'\D'), '')
        .replaceFirst(RegExp(r'^0+'), '');
    final mid = (machineUserId ?? '').trim();
    if (digits.length < 6 && mid.isEmpty) return null;

    // 1. Check local unmatched scans first
    final unmatched = List<Map<String, dynamic>>.from(
      unmatchedScansNotifier.value,
    );
    final matchIdx = unmatched.indexWhere((raw) {
      final rawDigits = (raw['phone'] ?? raw['machine_member_id'] ?? '')
          .toString()
          .replaceAll(RegExp(r'\D'), '')
          .replaceFirst(RegExp(r'^0+'), '');
      return rawDigits.isNotEmpty &&
          (rawDigits == digits ||
              rawDigits.endsWith(digits) ||
              digits.endsWith(rawDigits));
    });

    if (matchIdx != -1) {
      final raw = unmatched.removeAt(matchIdx);
      final cur = latestRecordNotifier.value;
      await logScan(
        weight: (raw['weight'] as num?)?.toDouble() ?? cur.weight,
        bodyFatPercent:
            (raw['body_fat_percent'] as num?)?.toDouble() ?? cur.bodyFatPercent,
        muscleMass:
            (raw['muscle_mass'] as num?)?.toDouble() ?? cur.muscleMass,
        waterContent:
            (raw['water_content'] as num?)?.toDouble() ?? cur.waterContent,
        skeletalMass:
            (raw['skeletal_mass'] as num?)?.toDouble() ?? cur.skeletalMass,
        source: raw['source']?.toString() ?? 'inbody_claim',
        extraMetrics: raw['extra_metrics'] is Map
            ? Map<String, dynamic>.from(raw['extra_metrics'] as Map)
            : const {},
      );
      unmatchedScansNotifier.value = unmatched;
      await _saveUnmatchedToLocal(unmatched);
      hasNewSyncedScanNotifier.value = true;
      return latestRecordNotifier.value;
    }

    // 2. Call Supabase inbody-claim Edge Function
    if (_client != null) {
      try {
        final res = await _client!.functions.invoke(
          'inbody-claim',
          body: {
            if (digits.isNotEmpty) 'phone': digits,
            if (mid.isNotEmpty) 'machineUserId': mid,
            if (datetimes != null && datetimes.isNotEmpty) 'datetimes': datetimes,
            if (userId != null && userId.isNotEmpty) 'userId': userId,
          },
        );
        final data = res.data;
        if (data is Map && data['scan'] is Map) {
          final scan = Map<String, dynamic>.from(data['scan'] as Map);
          final cur = latestRecordNotifier.value;
          final rawExtra = scan['extra_metrics'] is Map
              ? Map<String, dynamic>.from(scan['extra_metrics'] as Map)
              : <String, dynamic>{};
          await logScan(
            weight: (scan['weight'] as num?)?.toDouble() ??
                (scan['weight_kg'] as num?)?.toDouble() ??
                cur.weight,
            bodyFatPercent:
                (scan['body_fat_percent'] as num?)?.toDouble() ??
                    cur.bodyFatPercent,
            muscleMass: (scan['muscle_mass'] as num?)?.toDouble() ??
                (scan['muscle_mass_kg'] as num?)?.toDouble() ??
                cur.muscleMass,
            waterContent: (scan['water_content'] as num?)?.toDouble() ??
                (scan['water_content_kg'] as num?)?.toDouble() ??
                cur.waterContent,
            skeletalMass: (scan['skeletal_mass'] as num?)?.toDouble() ??
                (scan['skeletal_mass_kg'] as num?)?.toDouble() ??
                cur.skeletalMass,
            source: data['source']?.toString() ?? 'inbody_claim',
            extraMetrics: {
              ...rawExtra,
              if (scan['height_cm'] != null) 'height_cm': scan['height_cm'],
              if (scan['bmi'] != null) 'bmi': scan['bmi'],
              if (scan['bmr_kcal'] != null) 'bmr_kcal': scan['bmr_kcal'],
              if (scan['visceral_fat_level'] != null)
                'visceral_fat_level': scan['visceral_fat_level'],
              if (scan['inbody_score'] != null)
                'inbody_score': scan['inbody_score'],
            },
          );
          hasNewSyncedScanNotifier.value = true;
          return latestRecordNotifier.value;
        }
      } catch (e) {
        debugPrint('InbodyService.claimOrPullForPhone cloud notice: $e');
      }
    }

    // 3. Built-in trial sample fallback (Riya Menon, 9876543210)
    if (digits == '9876543210' || digits.endsWith('9876543210')) {
      await logScan(
        weight: 58.4,
        bodyFatPercent: 22.8,
        muscleMass: 25.2,
        waterContent: 33.1,
        skeletalMass: 24.4,
        source: 'inbody_trial_sample',
        extraMetrics: const {
          'height_cm': 164.0,
          'bmi': 21.7,
          'bmr_kcal': 1345,
          'visceral_fat_level': 5,
          'inbody_score': 78,
          'member_name': 'Riya Menon',
          'phone': '9876543210',
        },
      );
      hasNewSyncedScanNotifier.value = true;
      return latestRecordNotifier.value;
    }

    return null;
  }
}
