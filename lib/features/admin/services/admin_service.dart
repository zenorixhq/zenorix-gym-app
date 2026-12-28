import 'dart:convert';
import 'package:fitnessapp/core/constants/gym_branches.dart';
import 'package:fitnessapp/core/sync/gym_sync_service.dart';
import 'package:fitnessapp/features/admin/models/admin_models.dart';
import 'package:fitnessapp/features/admin/services/member_sheet_csv_service.dart';
import 'package:fitnessapp/features/community/services/community_service.dart';
import 'package:fitnessapp/features/membership/services/membership_service.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:fitnessapp/features/profile/services/user_profile_service.dart';
import 'package:fitnessapp/features/trainer/data/gym_classes_data.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/trainer/services/gym_classes_service.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Central reactive state & operations service for the Unit 45 Admin / Owner Panel.
/// Persists to SharedPreferences and broadcasts via GymSyncService.
class AdminService {
  static const String _prefKey = 'u45_admin_panel_state_v1';

  static SupabaseClient? get _client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  static const Map<String, int> planPrices = {
    'Monthly': 2500,
    'Quarterly': 6800,
    'Annual': 22000,
  };

  static final ValueNotifier<List<AdminMemberRecord>> membersNotifier =
      ValueNotifier<List<AdminMemberRecord>>(_seedMembers);

  static final ValueNotifier<String?> lastSyncStatusNotifier =
      ValueNotifier<String?>(null);

  static final ValueNotifier<bool> isSyncingNotifier =
      ValueNotifier<bool>(false);

  static final ValueNotifier<List<AdminStaffMember>> staffNotifier =
      ValueNotifier<List<AdminStaffMember>>(_seedStaff);

  static final ValueNotifier<List<AdminTransaction>> transactionsNotifier =
      ValueNotifier<List<AdminTransaction>>(_seedTransactions);

  static final ValueNotifier<List<AdminWorkItem>> workItemsNotifier =
      ValueNotifier<List<AdminWorkItem>>(_seedWorkItems);

  static final ValueNotifier<List<AdminInventoryProduct>> inventoryNotifier =
      ValueNotifier<List<AdminInventoryProduct>>(_seedInventory);

  static final ValueNotifier<List<AdminSupplier>> suppliersNotifier =
      ValueNotifier<List<AdminSupplier>>(_seedSuppliers);

  static final ValueNotifier<List<AdminCampaignDraft>> campaignsNotifier =
      ValueNotifier<List<AdminCampaignDraft>>(_seedCampaigns);

  static final ValueNotifier<List<AdminPromoOffer>> offersNotifier =
      ValueNotifier<List<AdminPromoOffer>>(_seedOffers);

  static final ValueNotifier<List<AdminCheckInRecord>> checkInsNotifier =
      ValueNotifier<List<AdminCheckInRecord>>(_seedCheckIns);

  /// Emails pre-registered by Admin to identify trainers on signup.
  /// When a user signs up with one of these emails, the system auto-assigns
  /// the 'trainer' role instead of requiring manual role selection.
  static final ValueNotifier<List<String>> invitedTrainerEmailsNotifier =
      ValueNotifier<List<String>>(_seedInvitedTrainerEmails);

  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    await _loadFromPrefs();
    await CoachStudioService.initialize();
    await CommunityService.initialize();
    await GymClassesService.initialize();

    GymSyncService.registerModule(
      key: 'admin_panel',
      exporter: exportStateMap,
      importer: importStateMap,
    );
    GymSyncService.registerHandler(_loadFromPrefs);
  }

  static Future<void> resetForTest() async {
    _initialized = false;
    membersNotifier.value = List<AdminMemberRecord>.from(_seedMembers);
    staffNotifier.value = List<AdminStaffMember>.from(_seedStaff);
    transactionsNotifier.value = List<AdminTransaction>.from(_seedTransactions);
    workItemsNotifier.value = List<AdminWorkItem>.from(_seedWorkItems);
    inventoryNotifier.value = List<AdminInventoryProduct>.from(_seedInventory);
    suppliersNotifier.value = List<AdminSupplier>.from(_seedSuppliers);
    campaignsNotifier.value = List<AdminCampaignDraft>.from(_seedCampaigns);
    offersNotifier.value = List<AdminPromoOffer>.from(_seedOffers);
    checkInsNotifier.value = List<AdminCheckInRecord>.from(_seedCheckIns);
    invitedTrainerEmailsNotifier.value = List<String>.from(_seedInvitedTrainerEmails);
  }

  static Map<String, dynamic> exportStateMap() {
    return {
      'members': membersNotifier.value.map((e) => e.toJson()).toList(),
      'staff': staffNotifier.value.map((e) => e.toJson()).toList(),
      'transactions': transactionsNotifier.value.map((e) => e.toJson()).toList(),
      'workItems': workItemsNotifier.value.map((e) => e.toJson()).toList(),
      'inventory': inventoryNotifier.value.map((e) => e.toJson()).toList(),
      'suppliers': suppliersNotifier.value.map((e) => e.toJson()).toList(),
      'campaigns': campaignsNotifier.value.map((e) => e.toJson()).toList(),
      'offers': offersNotifier.value.map((e) => e.toJson()).toList(),
      'checkIns': checkInsNotifier.value.map((e) => e.toJson()).toList(),
      'invitedTrainerEmails': invitedTrainerEmailsNotifier.value,
    };
  }

  static Future<void> importStateMap(dynamic data) async {
    if (data is Map) {
      _applyMap(Map<String, dynamic>.from(data));
      await _persist(broadcast: false);
    } else {
      await _loadFromPrefs();
    }
  }

  static void _applyMap(Map<String, dynamic> map) {
    List<T> decodeList<T>(String key, T Function(Map<String, dynamic>) fromJson, List<T> fallback) {
      final raw = map[key];
      if (raw is List && raw.isNotEmpty) {
        return raw
            .whereType<Map>()
            .map((m) => fromJson(Map<String, dynamic>.from(m)))
            .toList();
      }
      return fallback;
    }

    membersNotifier.value = decodeList('members', AdminMemberRecord.fromJson, membersNotifier.value);
    staffNotifier.value = decodeList('staff', AdminStaffMember.fromJson, staffNotifier.value);
    transactionsNotifier.value = decodeList('transactions', AdminTransaction.fromJson, transactionsNotifier.value);
    workItemsNotifier.value = decodeList('workItems', AdminWorkItem.fromJson, workItemsNotifier.value);
    inventoryNotifier.value = decodeList('inventory', AdminInventoryProduct.fromJson, inventoryNotifier.value);
    suppliersNotifier.value = decodeList('suppliers', AdminSupplier.fromJson, suppliersNotifier.value);
    campaignsNotifier.value = decodeList('campaigns', AdminCampaignDraft.fromJson, campaignsNotifier.value);
    offersNotifier.value = decodeList('offers', AdminPromoOffer.fromJson, offersNotifier.value);
    checkInsNotifier.value = decodeList('checkIns', AdminCheckInRecord.fromJson, checkInsNotifier.value);

    final rawEmails = map['invitedTrainerEmails'];
    if (rawEmails is List && rawEmails.isNotEmpty) {
      invitedTrainerEmailsNotifier.value =
          rawEmails.whereType<String>().map((e) => e.toLowerCase().trim()).toList();
    }
  }

  static Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          _applyMap(Map<String, dynamic>.from(decoded));
        }
      }
    } catch (e) {
      debugPrint('AdminService._loadFromPrefs error: $e');
    }
  }

  static Future<void> _persist({
    bool broadcast = true,
    String reason = 'admin_panel_updated',
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, jsonEncode(exportStateMap()));
    } catch (e) {
      debugPrint('AdminService._persist error: $e');
    }
    if (broadcast) {
      GymSyncService.broadcast(reason);
    }
  }

  // ==================== Computed Metrics ====================

  static int get activeMemberCount =>
      membersNotifier.value.where((m) => m.status != 'Expired').length;

  static int get expiringSoonCount =>
      membersNotifier.value.where((m) => m.status == 'Expiring soon').length;

  static int get checkInsTodayCount => checkInsNotifier.value.length;

  static int get todayCollectedAmount {
    return transactionsNotifier.value
        .where((t) => t.isToday && t.status == 'Received')
        .fold(0, (sum, t) => sum + t.amount);
  }

  static Map<String, int> get revenueBySource {
    final map = <String, int>{
      'Membership': 0,
      'PT': 0,
      'Classes': 0,
      'Store': 0,
    };
    for (final tx in transactionsNotifier.value) {
      if (tx.status == 'Refunded') continue;
      map[tx.source] = (map[tx.source] ?? 0) + tx.amount;
    }
    return map;
  }

  static Map<String, int> get hourlyAttendance {
    final buckets = <String, int>{
      '06:00': 0,
      '07:00': 0,
      '08:00': 0,
      '09:00': 0,
      '10:00': 0,
      '11:00': 0,
    };
    for (final c in checkInsNotifier.value) {
      final hourPart = c.time.split(':').first.padLeft(2, '0');
      final key = '$hourPart:00';
      if (buckets.containsKey(key)) {
        buckets[key] = buckets[key]! + 1;
      }
    }
    return buckets;
  }

  static Map<String, int> get floorUsageByZone {
    final map = <String, int>{
      'Strength floor': 0,
      'Cardio zone': 0,
      'Studio': 0,
    };
    for (final c in checkInsNotifier.value) {
      map[c.zone] = (map[c.zone] ?? 0) + 1;
    }
    return map;
  }

  static List<AdminInventoryProduct> get lowStockProducts =>
      inventoryNotifier.value.where((p) => p.isLowStock).toList();

  static List<AdminWorkItem> get openWorkItems =>
      workItemsNotifier.value.where((w) => !w.isCompleted).toList();

  static List<AdminWorkItem> get completedWorkItems =>
      workItemsNotifier.value.where((w) => w.isCompleted).toList();

  static List<AdminMemberRecord> get inactiveOrChurnRiskMembers =>
      membersNotifier.value
          .where((m) => m.daysSinceLastVisit >= 30 || m.status == 'Expired')
          .toList();

  static String computeNextExpiry(String currentExpiry, String plan) {
    final days = plan == 'Annual' ? 365 : (plan == 'Quarterly' ? 90 : 30);
    final now = DateTime.now();
    final target = now.add(Duration(days: days));
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${target.day} ${months[target.month - 1]} ${target.year}';
  }

  static String formatCurrency(int amount) {
    final s = amount.abs().toString();
    if (s.length <= 3) return '₹$s';
    final last3 = s.substring(s.length - 3);
    var rest = s.substring(0, s.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    return '₹${parts.join(',')},$last3';
  }

  static const List<String> _monthNames = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static String formatTimestamp([DateTime? dateTime]) {
    final now = dateTime ?? DateTime.now();
    final hour = now.hour == 0 ? 12 : (now.hour > 12 ? now.hour - 12 : now.hour);
    final minute = now.minute.toString().padLeft(2, '0');
    final ampm = now.hour >= 12 ? 'PM' : 'AM';
    return '${now.day} ${_monthNames[now.month - 1]} ${now.year}, $hour:$minute $ampm';
  }

  static String _todayLabel() {
    final now = DateTime.now();
    return '${now.day} ${_monthNames[now.month - 1]} ${now.year}';
  }

  // ==================== Actions ====================

  static Future<void> renewMember({
    required String memberId,
    required String plan,
    required String paymentStatus,
  }) async {
    final list = List<AdminMemberRecord>.from(membersNotifier.value);
    final idx = list.indexWhere((m) => m.id == memberId);
    if (idx == -1) return;

    final member = list[idx];
    final nextExpiry = computeNextExpiry(member.expiryDate, plan);
    list[idx] = member.copyWith(
      plan: plan,
      expiryDate: nextExpiry,
      status: 'Active',
    );
    membersNotifier.value = list;

    final amount = planPrices[plan] ?? 2500;
    final tx = AdminTransaction(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      invoiceNumber: 'U45-${(10000 + transactionsNotifier.value.length + 1).toString().padLeft(5, '0')}',
      memberName: member.name,
      source: 'Membership',
      description: '$plan membership renewal',
      date: _todayLabel(),
      timestamp: formatTimestamp(),
      status: paymentStatus,
      amount: amount,
      isToday: true,
    );
    transactionsNotifier.value = [tx, ...transactionsNotifier.value];

    // If renewing main client Anagh Sanil, ensure active membership state stays active
    if (member.name.toLowerCase().contains('anagh') &&
        MembershipService.isFrozenNotifier.value) {
      try {
        await MembershipService.unfreezeMembership();
      } catch (_) {}
    }

    await _persist(reason: 'admin_member_renewed');
  }

  static Future<void> assignMemberTrainer({
    required String memberId,
    required String trainerName,
  }) async {
    final list = List<AdminMemberRecord>.from(membersNotifier.value);
    final idx = list.indexWhere((m) => m.id == memberId);
    if (idx == -1) return;

    final member = list[idx];
    list[idx] = member.copyWith(assignedTrainer: trainerName);
    membersNotifier.value = list;

    // Recalculate assigned member counts on staff records
    final updatedStaff = staffNotifier.value.map((s) {
      if (s.role != 'Trainer') return s;
      final count = list.where((m) => m.assignedTrainer == s.name).length;
      return s.copyWith(assignedMembers: count);
    }).toList();
    staffNotifier.value = updatedStaff;

    final currentUid = _client?.auth.currentUser?.id;
    final currentEmail = (_client?.auth.currentUser?.email ?? '').trim().toLowerCase();
    final isCurrentUser = (currentUid != null &&
            (member.linkedUserId == currentUid || member.id == currentUid)) ||
        (currentEmail.isNotEmpty &&
            member.email.trim().toLowerCase() == currentEmail) ||
        (member.name.trim().isNotEmpty &&
            member.name.trim().toLowerCase() ==
                UserProfileService.currentProfile.fullName.trim().toLowerCase());
    if (isCurrentUser) {
      CoachStudioService.assignedCoachNotifier.value = trainerName;
    }

    await _syncAssignmentToSupabase(member, trainerName);
    await _persist(reason: 'admin_trainer_assigned');
  }

  static final RegExp _uuidRegex = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  static Future<void> _syncAssignmentToSupabase(
    AdminMemberRecord member,
    String trainerName,
  ) async {
    final client = _client;
    if (client == null) return;
    try {
      final isMemberIdUuid = _uuidRegex.hasMatch(member.id);
      final effectiveMemberUid =
          (member.linkedUserId != null && _uuidRegex.hasMatch(member.linkedUserId!))
              ? member.linkedUserId!
              : (isMemberIdUuid && member.plan == 'App Signup · Active'
                  ? member.id
                  : null);
      final cleanEmail = member.email.trim().toLowerCase();
      final nowIso = DateTime.now().toUtc().toIso8601String();

      if (effectiveMemberUid != null) {
        await client
            .from('coach_assignments')
            .update({'active': false, 'updated_at': nowIso})
            .eq('member_id', effectiveMemberUid)
            .eq('active', true);
      }
      if (cleanEmail.isNotEmpty) {
        await client
            .from('coach_assignments')
            .update({'active': false, 'updated_at': nowIso})
            .ilike('member_email', cleanEmail)
            .eq('active', true);
      }
      if (effectiveMemberUid == null && cleanEmail.isEmpty && member.name.trim().isNotEmpty) {
        await client
            .from('coach_assignments')
            .update({'active': false, 'updated_at': nowIso})
            .ilike('member_name', member.name.trim())
            .eq('active', true);
      }

      if (trainerName.isNotEmpty) {
        String? coachUuid;
        final coachProfiles = await client
            .from('profiles')
            .select('id')
            .inFilter('role', ['trainer', 'coach'])
            .ilike('full_name', trainerName.trim())
            .limit(1);
        if (coachProfiles.isNotEmpty) {
          coachUuid = coachProfiles.first['id']?.toString();
        }

        await client.from('coach_assignments').insert({
          'member_id': ?effectiveMemberUid,
          if (cleanEmail.isNotEmpty) 'member_email': cleanEmail,
          'coach_id': ?coachUuid,
          'member_name': member.name,
          'member_phone': member.phone,
          'coach_name': trainerName,
          'branch': GymBranches.shortName(member.gymBranch),
          'active': true,
          'updated_at': nowIso,
        });
      }

      // Keep member_enrollments.trainer_name aligned if this record came from member_enrollments
      if (isMemberIdUuid && member.id != effectiveMemberUid) {
        try {
          await client
              .from('member_enrollments')
              .update({'trainer_name': trainerName.trim()})
              .eq('id', member.id);
        } catch (_) {}
      }
    } catch (e) {
      debugPrint('AdminService._syncAssignmentToSupabase notice: $e');
    }
  }

  /// Pre-assigns a coach by email/phone before the member logs in for the first time.
  static Future<void> preAssignCoachByContact({
    required String name,
    String? email,
    String? phone,
    required String trainerName,
    String branch = 'Vyttila',
  }) async {
    final cleanName = name.trim();
    final cleanEmail = (email ?? '').trim().toLowerCase();
    final cleanPhone = (phone ?? '').trim();

    final list = List<AdminMemberRecord>.from(membersNotifier.value);
    final idx = list.indexWhere(
      (m) => m.name.trim().toLowerCase() == cleanName.toLowerCase(),
    );
    if (idx != -1) {
      list[idx] = list[idx].copyWith(assignedTrainer: trainerName);
    } else {
      list.insert(
        0,
        AdminMemberRecord(
          id: 'pre_${DateTime.now().millisecondsSinceEpoch}',
          name: cleanName,
          plan: 'Monthly',
          expiryDate: '30 Dec 2026',
          status: 'Active',
          assignedTrainer: trainerName,
          phone: cleanPhone,
          gymBranch: GymBranches.normalize(branch),
          daysSinceLastVisit: 0,
          lastVisitDate: 'Pending signup',
        ),
      );
    }
    membersNotifier.value = list;

    final client = _client;
    if (client != null) {
      try {
        if (cleanEmail.isNotEmpty) {
          await client
              .from('coach_assignments')
              .update({'active': false})
              .ilike('member_email', cleanEmail)
              .eq('active', true);
        }
        if (trainerName.isNotEmpty) {
          String? coachUuid;
          final coachProfiles = await client
              .from('profiles')
              .select('id')
              .eq('role', 'trainer')
              .ilike('full_name', trainerName.trim())
              .limit(1);
          if (coachProfiles.isNotEmpty) {
            coachUuid = coachProfiles.first['id']?.toString();
          }
          await client.from('coach_assignments').insert({
            'coach_id': ?coachUuid,
            'member_name': cleanName,
            'member_email': cleanEmail,
            'member_phone': cleanPhone,
            'coach_name': trainerName,
            'branch': GymBranches.shortName(branch),
            'active': true,
          });
        }
      } catch (e) {
        debugPrint('AdminService.preAssignCoachByContact notice: $e');
      }
    }

    await _persist(reason: 'admin_pre_assign_coach');
  }

  /// Syncs registered members (100+), sheet enrollments, and active coach assignments from Supabase.
  static Future<void> syncFromSupabase() async {
    final client = _client;
    if (client == null) {
      lastSyncStatusNotifier.value = 'Offline (Supabase client unavailable)';
      return;
    }
    isSyncingNotifier.value = true;
    try {
      final errors = <String>[];

      List<dynamic> profileRows = const [];
      try {
        profileRows = await client
            .from('profiles')
            .select('*')
            .inFilter('role', ['member', 'client'])
            .limit(1000);
      } catch (e) {
        errors.add('profiles: $e');
        debugPrint('AdminService profiles sync notice: $e');
      }

      List<dynamic> assignmentRows = const [];
      try {
        assignmentRows = await client
            .from('coach_assignments')
            .select('*')
            .eq('active', true)
            .limit(1000);
      } catch (e) {
        debugPrint('AdminService coach_assignments sync notice: $e');
      }

      List<dynamic> enrollmentRows = const [];
      try {
        try {
          enrollmentRows = await client
              .from('member_enrollments')
              .select('*, profiles:user_id(id, full_name, email, phone, gym_branch)')
              .order('created_at', ascending: false)
              .limit(2000);
        } catch (_) {
          enrollmentRows = await client
              .from('member_enrollments')
              .select('*')
              .order('created_at', ascending: false)
              .limit(2000);
        }
      } catch (e) {
        errors.add('member_enrollments: $e');
        debugPrint('AdminService member_enrollments sync notice: $e');
      }

      final coachByMemberId = <String, String>{};
      final coachByEmail = <String, String>{};
      final coachByName = <String, String>{};
      for (final a in assignmentRows) {
        final mId = a['member_id']?.toString() ?? '';
        final mEmail = (a['member_email']?.toString() ?? '').trim().toLowerCase();
        final mName = (a['member_name']?.toString() ?? '').trim().toLowerCase();
        final cName = a['coach_name']?.toString() ?? '';
        if (mId.isNotEmpty) coachByMemberId[mId] = cName;
        if (mEmail.isNotEmpty) coachByEmail[mEmail] = cName;
        if (mName.isNotEmpty) coachByName[mName] = cName;
      }

      final hasCloudData = enrollmentRows.isNotEmpty || profileRows.isNotEmpty;
      final seedIds = _seedMembers.map((m) => m.id).toSet();
      final current = hasCloudData
          ? membersNotifier.value
              .where((m) => m.id.startsWith('enroll_') && !seedIds.contains(m.id))
              .toList()
          : List<AdminMemberRecord>.from(membersNotifier.value);

      // 1. Merge structured front-desk enrollments from member_enrollments
      for (final row in enrollmentRows) {
        final e = Map<String, dynamic>.from(row as Map);
        final joinedProfile = e['profiles'] is Map
            ? Map<String, dynamic>.from(e['profiles'] as Map)
            : null;
        final eid = e['id']?.toString() ?? '';
        final mName = (e['member_name']?.toString() ??
                joinedProfile?['full_name']?.toString() ??
                '')
            .trim();
        if (eid.isEmpty || mName.isEmpty) continue;
        final rawPhone = (e['phone']?.toString() ?? '').trim();
        final phone = rawPhone.isNotEmpty
            ? rawPhone
            : (joinedProfile?['phone']?.toString() ?? '').trim();
        final email = MemberSheetCsvService.normalizeEmail(
          (e['email']?.toString() ?? '').isNotEmpty
              ? e['email']?.toString()
              : joinedProfile?['email']?.toString(),
        );
        final doa = MemberSheetCsvService.parseSheetDate(e['admission_date']?.toString());
        final doj = MemberSheetCsvService.parseSheetDate(e['joining_date']?.toString());
        final doe = MemberSheetCsvService.parseSheetDate(e['expiry_date']?.toString());
        final freezeDays = (e['freeze_days'] as num?)?.toInt() ?? 0;
        final freezeStart =
            MemberSheetCsvService.parseSheetDate(e['freeze_start_date']?.toString());
        final linkedUid = e['user_id']?.toString() ?? joinedProfile?['id']?.toString();
        final trainer = (e['trainer_name']?.toString() ?? '').trim();
        final fallbackTrainer = coachByMemberId[linkedUid ?? ''] ??
            coachByEmail[email.toLowerCase()] ??
            coachByName[mName.toLowerCase()] ??
            '';
        final rawPkg = (e['package_type']?.toString() ?? 'Monthly').trim();
        final provisional = AdminMemberRecord(
          id: eid,
          name: mName,
          plan: rawPkg,
          expiryDate: doe != null
              ? MemberSheetCsvService.formatDisplayDate(doe)
              : (rawPkg.toLowerCase().contains('pending') ? 'Pending start' : 'Active'),
          status: 'Active',
          assignedTrainer: trainer.isNotEmpty ? trainer : fallbackTrainer,
          phone: phone,
          gymBranch: GymBranches.normalize(
            (e['gym_branch']?.toString() ?? '').isNotEmpty
                ? e['gym_branch']!.toString()
                : (joinedProfile?['gym_branch']?.toString() ?? 'Vyttila'),
          ),
          daysSinceLastVisit: 0,
          lastVisitDate: doj != null
              ? MemberSheetCsvService.formatDisplayDate(doj)
              : 'Active',
          email: email,
          executiveName: (e['executive_name']?.toString() ?? '').trim(),
          admissionDate: doa,
          joiningDate: doj,
          expiryDateValue: doe,
          freezeDays: freezeDays,
          freezeStartDate: freezeStart,
          isJoint: e['is_joint'] == true || mName.contains('&'),
          linkedUserId: linkedUid,
          notes: (e['notes']?.toString() ?? '').trim(),
        );
        final rec = provisional.copyWith(status: provisional.computedStatus);
        final phoneKey = MemberSheetCsvService.normalizePhoneKey(phone);
        final idx = current.indexWhere(
          (m) =>
              m.id == eid ||
              (linkedUid != null && linkedUid.isNotEmpty && m.linkedUserId == linkedUid) ||
              (email.isNotEmpty && m.email.toLowerCase() == email) ||
              (phoneKey.length == 10 &&
                  MemberSheetCsvService.normalizePhoneKey(m.phone) == phoneKey),
        );
        if (idx != -1) {
          current[idx] = rec;
        } else {
          current.add(rec);
        }
      }

      // 2. Merge auth profiles so unlinked app users also show as Active members
      for (final p in profileRows) {
        final uid = p['id']?.toString() ?? '';
        if (uid.isEmpty) continue;
        final rawName = (p['full_name']?.toString() ?? '').trim();
        final pEmail = MemberSheetCsvService.normalizeEmail(p['email']?.toString());
        final emailPrefix = (p['email']?.toString() ?? '').split('@').first.trim();
        final phoneStr = (p['phone']?.toString() ?? '').trim();
        final phoneKey = MemberSheetCsvService.normalizePhoneKey(phoneStr);
        final name = rawName.isNotEmpty
            ? rawName
            : (emailPrefix.isNotEmpty
                ? emailPrefix
                : (phoneStr.isNotEmpty ? phoneStr : 'Member'));
        final assigned = coachByMemberId[uid] ??
            coachByEmail[pEmail.toLowerCase()] ??
            coachByName[name.toLowerCase()] ??
            '';
        final existingIdx = current.indexWhere(
          (m) =>
              m.id == uid ||
              m.linkedUserId == uid ||
              (pEmail.isNotEmpty && m.email.toLowerCase() == pEmail) ||
              (phoneKey.length == 10 &&
                  MemberSheetCsvService.normalizePhoneKey(m.phone) == phoneKey) ||
              m.name.trim().toLowerCase() == name.toLowerCase(),
        );
        if (existingIdx != -1) {
          final existing = current[existingIdx];
          current[existingIdx] = existing.copyWith(
            linkedUserId: uid,
            email: existing.email.isNotEmpty ? existing.email : pEmail,
            phone: existing.phone.isNotEmpty ? existing.phone : phoneStr,
            assignedTrainer: existing.assignedTrainer.isNotEmpty
                ? existing.assignedTrainer
                : assigned,
          );
        } else {
          current.add(
            AdminMemberRecord(
              id: uid,
              name: name,
              plan: 'App Signup · Active',
              expiryDate: 'Active',
              status: 'Active',
              assignedTrainer: assigned,
              phone: phoneStr,
              gymBranch: GymBranches.normalize(p['gym_branch']?.toString() ?? 'Vyttila'),
              daysSinceLastVisit: 0,
              lastVisitDate: 'Active',
              email: pEmail,
              linkedUserId: uid,
            ),
          );
        }
      }

      membersNotifier.value = current;

      // 3. Sync coaches/trainers from profiles & invited_coaches into staffNotifier
      try {
        final trainerProfiles = await client
            .from('profiles')
            .select('*')
            .inFilter('role', ['trainer', 'coach'])
            .limit(200);
        List<dynamic> invitedRows = const [];
        try {
          invitedRows = await client.from('invited_coaches').select().limit(200);
        } catch (_) {}

        final existingByName = {
          for (final s in staffNotifier.value) s.name.trim().toLowerCase(): s,
        };
        final mergedStaff = <AdminStaffMember>[
          // Keep non-trainer staff (e.g. Receptionist, Manager)
          ...staffNotifier.value.where((s) => s.role != 'Trainer'),
        ];
        final seenCoachNames = <String>{};
        final seenCoachEmails = <String>{};
        final invitedEmails = <String>{...invitedTrainerEmailsNotifier.value};

        void addOrMergeCoach({
          required String id,
          required String name,
          required String email,
          required String phone,
          required String branch,
          String specialty = 'Strength & Conditioning',
        }) {
          final cleanName = name.trim();
          final cleanEmail = email.trim().toLowerCase();
          if (cleanName.isEmpty) return;
          if (cleanEmail.isNotEmpty && seenCoachEmails.contains(cleanEmail)) return;
          if (!seenCoachNames.add(cleanName.toLowerCase())) return;
          if (cleanEmail.isNotEmpty) seenCoachEmails.add(cleanEmail);

          final prev = existingByName[cleanName.toLowerCase()];
          final assignedCount = current
              .where((m) => m.assignedTrainer.trim().toLowerCase() == cleanName.toLowerCase())
              .length;
          mergedStaff.add(
            AdminStaffMember(
              id: prev?.id ?? id,
              name: cleanName,
              role: 'Trainer',
              sessionsDelivered: prev?.sessionsDelivered ?? 0,
              assignedMembers: assignedCount,
              isPresentToday: prev?.isPresentToday ?? true,
              permissions: prev?.permissions ?? const ['Member directory', 'Schedule'],
              gymBranch: GymBranches.normalize(branch.isNotEmpty ? branch : (prev?.gymBranch ?? 'Vyttila')),
            ),
          );
        }

        for (final raw in trainerProfiles) {
          final row = Map<String, dynamic>.from(raw as Map);
          final email = (row['email']?.toString() ?? '').trim();
          final rawName = (row['full_name']?.toString() ?? '').trim();
          final displayName = rawName.isNotEmpty ? rawName : email.split('@').first.trim();
          addOrMergeCoach(
            id: row['id']?.toString() ?? 'coach_${displayName.toLowerCase()}',
            name: displayName,
            email: email,
            phone: (row['phone']?.toString() ?? '').trim(),
            branch: (row['gym_branch']?.toString() ?? 'Vyttila').trim(),
            specialty: (row['specialization']?.toString() ?? 'Personal Training').trim(),
          );
        }

        for (final raw in invitedRows) {
          final row = Map<String, dynamic>.from(raw as Map);
          final email = (row['email']?.toString() ?? '').trim().toLowerCase();
          if (email.isNotEmpty) invitedEmails.add(email);
          final rawName = (row['full_name']?.toString() ?? '').trim();
          final displayName = rawName.isNotEmpty ? rawName : email.split('@').first.trim();
          addOrMergeCoach(
            id: 'invited_${email.isNotEmpty ? email : displayName.toLowerCase()}',
            name: displayName,
            email: email,
            phone: '',
            branch: 'Vyttila',
          );
        }

        // Preserve any locally added trainers not yet in Supabase
        for (final local in staffNotifier.value.where((s) => s.role == 'Trainer')) {
          if (!seenCoachNames.contains(local.name.trim().toLowerCase())) {
            final assignedCount = current
                .where((m) => m.assignedTrainer.trim().toLowerCase() == local.name.trim().toLowerCase())
                .length;
            mergedStaff.add(local.copyWith(assignedMembers: assignedCount));
          }
        }

        staffNotifier.value = mergedStaff;
        invitedTrainerEmailsNotifier.value = invitedEmails.toList();
      } catch (e) {
        debugPrint('AdminService coach sync notice: $e');
      }

      await GymClassesService.syncTrainersFromSupabase();
      await _persist(broadcast: false);
      if (errors.isNotEmpty && !hasCloudData) {
        lastSyncStatusNotifier.value = 'Sync blocked: ${errors.join(' | ')}';
      } else {
        lastSyncStatusNotifier.value =
            'Synced ${enrollmentRows.length} enrollments • ${profileRows.length} profiles';
      }
    } catch (e) {
      lastSyncStatusNotifier.value = 'Sync error: $e';
      debugPrint('AdminService.syncFromSupabase notice: $e');
    } finally {
      isSyncingNotifier.value = false;
    }
  }

  static Map<String, dynamic> _toEnrollmentPayload(AdminMemberRecord r) {
    String? isoDate(DateTime? d) => d == null
        ? null
        : '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

    return {
      'member_name': r.name.trim(),
      'phone': r.phone.trim(),
      'email': r.email.trim().toLowerCase(),
      'package_type': r.plan.trim(),
      'admission_date': isoDate(r.admissionDate),
      'joining_date': isoDate(r.joiningDate),
      'expiry_date': isoDate(r.expiryDateValue),
      'trainer_name': r.assignedTrainer.trim(),
      'executive_name': r.executiveName.trim(),
      'freeze_days': r.freezeDays,
      'freeze_start_date': isoDate(r.freezeStartDate),
      'gym_branch': GymBranches.normalize(r.gymBranch),
      'is_joint': r.isJoint || r.name.contains('&'),
      'notes': r.notes.trim(),
      if (r.linkedUserId != null && r.linkedUserId!.isNotEmpty)
        'user_id': r.linkedUserId,
    };
  }

  /// Creates or updates a member enrollment locally and in Supabase `member_enrollments`.
  static Future<void> upsertMemberEnrollment(AdminMemberRecord record) async {
    final normalized = record.copyWith(
      status: record.computedStatus,
      expiryDate: record.expiryDateValue != null
          ? MemberSheetCsvService.formatDisplayDate(record.expiryDateValue)
          : (record.isPendingStart ? 'Pending start' : record.expiryDate),
    );
    final list = List<AdminMemberRecord>.from(membersNotifier.value);
    final idx = list.indexWhere((m) => m.id == normalized.id);
    if (idx != -1) {
      list[idx] = normalized;
    } else {
      list.insert(0, normalized);
    }
    membersNotifier.value = list;
    await _persist(reason: 'admin_upsert_enrollment');

    final client = _client;
    if (client == null) return;
    try {
      final payload = _toEnrollmentPayload(normalized);
      final isUuid = RegExp(
        r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
      ).hasMatch(normalized.id);
      if (isUuid && idx != -1) {
        await client.from('member_enrollments').update(payload).eq('id', normalized.id);
      } else {
        await client.from('member_enrollments').insert(payload);
      }
    } catch (e) {
      debugPrint('AdminService.upsertMemberEnrollment notice: $e');
    }
  }

  /// Bulk imports rows parsed from Unit 45's CSV sheet, deduplicating by phone or email.
  static Future<int> bulkImportEnrollments(List<AdminMemberRecord> records) async {
    if (records.isEmpty) return 0;
    final list = List<AdminMemberRecord>.from(membersNotifier.value);
    int imported = 0;

    for (final raw in records) {
      final r = raw.copyWith(status: raw.computedStatus);
      final phoneKey = MemberSheetCsvService.normalizePhoneKey(r.phone);
      final emailKey = r.email.trim().toLowerCase();
      final idx = list.indexWhere(
        (m) =>
            m.id == r.id ||
            (emailKey.isNotEmpty && m.email.toLowerCase() == emailKey) ||
            (phoneKey.length == 10 &&
                MemberSheetCsvService.normalizePhoneKey(m.phone) == phoneKey),
      );
      if (idx != -1) {
        list[idx] = r.copyWith(linkedUserId: list[idx].linkedUserId ?? r.linkedUserId);
      } else {
        list.insert(0, r);
      }
      imported++;
    }

    membersNotifier.value = list;
    await _persist(reason: 'admin_bulk_import_enrollments');

    final client = _client;
    if (client != null) {
      try {
        final payloads = records.map(_toEnrollmentPayload).toList();
        await client.from('member_enrollments').insert(payloads);
      } catch (e) {
        debugPrint('AdminService.bulkImportEnrollments notice: $e');
      }
    }
    return imported;
  }

  /// Freezes a membership for [days], automatically extending DOE if set.
  static Future<void> freezeMembership(
    String memberId,
    int days, {
    DateTime? startDate,
  }) async {
    if (days <= 0) return;
    final list = List<AdminMemberRecord>.from(membersNotifier.value);
    final idx = list.indexWhere((m) => m.id == memberId);
    if (idx == -1) return;
    final existing = list[idx];
    final newFreezeDays = existing.freezeDays + days;
    final newDoe = existing.expiryDateValue?.add(Duration(days: days));
    final updated = existing.copyWith(
      freezeDays: newFreezeDays,
      freezeStartDate: startDate ?? DateTime.now(),
      expiryDateValue: newDoe,
      expiryDate: newDoe != null
          ? MemberSheetCsvService.formatDisplayDate(newDoe)
          : existing.expiryDate,
    );
    await upsertMemberEnrollment(updated.copyWith(status: updated.computedStatus));
  }

  static Future<void> addOrUpdateStaff(AdminStaffMember staff) async {
    final list = List<AdminStaffMember>.from(staffNotifier.value);
    final idx = list.indexWhere((s) => s.id == staff.id);
    if (idx != -1) {
      list[idx] = staff;
    } else {
      list.insert(0, staff);
    }
    staffNotifier.value = list;
    await _persist(reason: 'admin_staff_updated');
  }

  static Future<void> toggleStaffAttendance(String staffId) async {
    final list = List<AdminStaffMember>.from(staffNotifier.value);
    final idx = list.indexWhere((s) => s.id == staffId);
    if (idx == -1) return;
    list[idx] = list[idx].copyWith(isPresentToday: !list[idx].isPresentToday);
    staffNotifier.value = list;
    await _persist(reason: 'admin_staff_attendance');
  }

  static Future<void> recordPayment({
    required String memberName,
    required String source,
    required int amount,
    required String status,
    String? customDescription,
    String? timestamp,
  }) async {
    final now = DateTime.now();
    final tx = AdminTransaction(
      id: 'tx_${now.millisecondsSinceEpoch}',
      invoiceNumber: 'U45-${(10000 + transactionsNotifier.value.length + 30).toString().padLeft(5, '0')}',
      memberName: memberName,
      source: source,
      description: customDescription ?? '$source payment',
      date: _todayLabel(),
      timestamp: timestamp ?? formatTimestamp(now),
      status: status,
      amount: amount,
      isToday: true,
    );
    transactionsNotifier.value = [tx, ...transactionsNotifier.value];
    await _persist(reason: 'admin_payment_recorded');
  }

  /// Automatically records membership plan purchases, extensions, and changes made by clients in the app.
  /// Generates a financial transaction with timestamp, invoice number, and updates the member's active plan.
  static Future<AdminTransaction> recordMembershipPayment({
    required String memberName,
    required String tier,
    required String billingPeriod,
    required int amount,
    String? paymentId,
    bool isExtension = false,
    DateTime? renewalDate,
    String? gymBranch,
  }) async {
    final now = DateTime.now();
    final tierTitle = MembershipService.tierDisplayName(tier);
    final periodClean = billingPeriod.toLowerCase();
    final periodLabel = periodClean == 'yearly'
        ? 'Annual'
        : (periodClean == 'quarterly' ? 'Quarterly' : 'Monthly');

    final actionLabel = isExtension ? 'membership extension' : 'membership plan change';
    final description = '$tierTitle ($periodLabel) $actionLabel';

    final invoiceNumber =
        'U45-${(10000 + transactionsNotifier.value.length + 1).toString().padLeft(5, '0')}';

    final ts = formatTimestamp(now);

    final tx = AdminTransaction(
      id: paymentId ?? 'tx_${now.millisecondsSinceEpoch}',
      invoiceNumber: invoiceNumber,
      memberName: memberName,
      source: 'Membership',
      description: description,
      date: _todayLabel(),
      timestamp: ts,
      status: 'Received',
      amount: amount,
      isToday: true,
    );

    transactionsNotifier.value = [tx, ...transactionsNotifier.value];

    await syncMemberPlan(
      memberName: memberName,
      tier: tier,
      billingPeriod: billingPeriod,
      renewalDate: renewalDate,
      gymBranch: gymBranch,
    );
    return tx;
  }

  /// Synchronizes a member's active membership plan, expiry date, and Coach
  /// Studio tier across Admin and Trainer views (used by both paid & free plans).
  static Future<void> syncMemberPlan({
    required String memberName,
    required String tier,
    required String billingPeriod,
    DateTime? renewalDate,
    String? gymBranch,
  }) async {
    final now = DateTime.now();
    final tierTitle = MembershipService.tierDisplayName(tier);
    final periodClean = billingPeriod.toLowerCase();
    final periodLabel = periodClean == 'yearly'
        ? 'Annual'
        : (periodClean == 'quarterly' ? 'Quarterly' : 'Monthly');

    final mList = List<AdminMemberRecord>.from(membersNotifier.value);
    final memberLower = memberName.trim().toLowerCase();
    final idx = mList.indexWhere((m) =>
        m.name.trim().toLowerCase() == memberLower ||
        (m.id == 'm_0' && memberLower.contains('anagh')));

    final renewal = renewalDate ?? MembershipService.renewalDateNotifier.value;
    final expiryFormatted =
        '${renewal.day} ${_monthNames[renewal.month - 1]} ${renewal.year}';

    if (idx != -1) {
      final existing = mList[idx];
      mList[idx] = existing.copyWith(
        plan: '$tierTitle ($periodLabel)',
        expiryDate: expiryFormatted,
        status: 'Active',
        gymBranch: (gymBranch != null && gymBranch.isNotEmpty)
            ? gymBranch
            : existing.gymBranch,
        daysSinceLastVisit: 0,
        lastVisitDate: 'Today',
      );
    } else {
      final newMember = AdminMemberRecord(
        id: 'm_${now.millisecondsSinceEpoch}',
        name: memberName,
        plan: '$tierTitle ($periodLabel)',
        expiryDate: expiryFormatted,
        status: 'Active',
        assignedTrainer: '',
        gymBranch: (gymBranch != null && gymBranch.isNotEmpty)
            ? gymBranch
            : GymBranches.vyttila,
        daysSinceLastVisit: 0,
        lastVisitDate: 'Today',
      );
      mList.insert(0, newMember);
    }
    membersNotifier.value = mList;

    await CoachStudioService.syncMemberSubscriptionTier(
      memberName: memberName,
      tier: tier,
    );

    await _persist(reason: 'membership_payment_recorded');
  }

  static Future<void> refundTransaction(String txId) async {
    final list = List<AdminTransaction>.from(transactionsNotifier.value);
    final idx = list.indexWhere((t) => t.id == txId);
    if (idx == -1) return;
    list[idx] = list[idx].copyWith(status: 'Refunded');
    transactionsNotifier.value = list;
    await _persist(reason: 'admin_tx_refunded');
  }

  static Future<void> logWorkItem({
    required String title,
    required String type,
    required String location,
    required String dueDate,
  }) async {
    final item = AdminWorkItem(
      id: 'wi_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      type: type,
      location: location,
      dueDate: dueDate,
    );
    workItemsNotifier.value = [item, ...workItemsNotifier.value];
    await _persist(reason: 'admin_work_item_logged');
  }

  static Future<void> resolveWorkItem(String id) async {
    final list = List<AdminWorkItem>.from(workItemsNotifier.value);
    final idx = list.indexWhere((w) => w.id == id);
    if (idx == -1) return;
    list[idx] = list[idx].copyWith(isCompleted: !list[idx].isCompleted);
    workItemsNotifier.value = list;
    await _persist(reason: 'admin_work_item_resolved');
  }

  static Future<void> addInventoryProduct(AdminInventoryProduct product) async {
    inventoryNotifier.value = [product, ...inventoryNotifier.value];
    await _persist(reason: 'admin_product_added');
  }

  static Future<void> recordStockMovement({
    required String productId,
    required bool isSale,
    required int quantity,
    String? memberName,
  }) async {
    final list = List<AdminInventoryProduct>.from(inventoryNotifier.value);
    final idx = list.indexWhere((p) => p.id == productId);
    if (idx == -1) return;
    final p = list[idx];
    final nextStock = isSale ? (p.stock - quantity).clamp(0, 9999) : p.stock + quantity;
    list[idx] = p.copyWith(stock: nextStock);
    inventoryNotifier.value = list;

    if (isSale && quantity > 0) {
      await recordPayment(
        memberName: memberName ?? 'Walk-in Member',
        source: 'Store',
        amount: p.unitPrice * quantity,
        status: 'Received',
        customDescription: '${p.name} × $quantity',
      );
      return;
    }
    await _persist(reason: 'admin_stock_updated');
  }

  static Future<void> addSupplier(AdminSupplier supplier) async {
    suppliersNotifier.value = [supplier, ...suppliersNotifier.value];
    await _persist(reason: 'admin_supplier_added');
  }

  static Future<void> createCampaignDraft({
    required String title,
    required String channel,
    required String audience,
    required String offerCode,
    required String message,
    bool sendNow = false,
  }) async {
    final draft = AdminCampaignDraft(
      id: 'cmp_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      channel: channel,
      audience: audience,
      offerCode: offerCode,
      message: message,
      isSent: sendNow,
      createdAt: _todayLabel(),
    );
    campaignsNotifier.value = [draft, ...campaignsNotifier.value];
    await _persist(reason: 'admin_campaign_created');
  }

  static Future<void> sendCampaignDraft(String campaignId) async {
    final list = List<AdminCampaignDraft>.from(campaignsNotifier.value);
    final idx = list.indexWhere((c) => c.id == campaignId);
    if (idx == -1) return;
    list[idx] = list[idx].copyWith(isSent: true);
    campaignsNotifier.value = list;
    await _persist(reason: 'admin_campaign_sent');
  }

  static Future<void> createPromoOffer(AdminPromoOffer offer) async {
    offersNotifier.value = [offer, ...offersNotifier.value];
    await _persist(reason: 'admin_offer_created');
  }

  static Future<void> markChurnReviewed(String memberId) async {
    final list = List<AdminMemberRecord>.from(membersNotifier.value);
    final idx = list.indexWhere((m) => m.id == memberId);
    if (idx == -1) return;
    list[idx] = list[idx].copyWith(churnReviewed: !list[idx].churnReviewed);
    membersNotifier.value = list;
    await _persist(reason: 'admin_churn_reviewed');
  }

  static Future<void> recordCheckIn({
    required String memberName,
    required String zone,
    required String time,
  }) async {
    final rec = AdminCheckInRecord(
      id: 'chk_${DateTime.now().millisecondsSinceEpoch}',
      memberName: memberName,
      zone: zone,
      time: time,
    );
    checkInsNotifier.value = [rec, ...checkInsNotifier.value];

    final mList = List<AdminMemberRecord>.from(membersNotifier.value);
    final idx = mList.indexWhere((m) => m.name.toLowerCase() == memberName.toLowerCase());
    if (idx != -1) {
      mList[idx] = mList[idx].copyWith(
        daysSinceLastVisit: 0,
        lastVisitDate: _todayLabel(),
        churnReviewed: false,
      );
      membersNotifier.value = mList;
    }

    await _persist(reason: 'admin_checkin_recorded');
  }

  // ==================== Trainer Invitation ====================

  /// Check whether an email was pre-registered by Admin as a trainer invite.
  static bool isInvitedTrainerEmail(String email) {
    final normalized = email.toLowerCase().trim();
    return invitedTrainerEmailsNotifier.value.contains(normalized);
  }

  /// Admin invites a trainer by their email. On signup with this email
  /// the system will auto-assign the 'trainer' role.
  static Future<void> inviteTrainerEmail(String email) async {
    final normalized = email.toLowerCase().trim();
    if (normalized.isEmpty) return;
    final list = List<String>.from(invitedTrainerEmailsNotifier.value);
    if (!list.contains(normalized)) {
      list.add(normalized);
      invitedTrainerEmailsNotifier.value = list;
      await _persist(reason: 'admin_trainer_invited');
    }
    final client = _client;
    if (client != null) {
      try {
        await client.from('invited_coaches').upsert({
          'email': normalized,
          'invited_by': client.auth.currentUser?.id,
        }, onConflict: 'email');
        await syncFromSupabase();
      } catch (e) {
        debugPrint('AdminService.inviteTrainerEmail notice: $e');
      }
    }
  }

  /// Remove a pending trainer invitation.
  static Future<void> revokeTrainerInvite(String email) async {
    final normalized = email.toLowerCase().trim();
    final list = List<String>.from(invitedTrainerEmailsNotifier.value);
    list.remove(normalized);
    invitedTrainerEmailsNotifier.value = list;
    await _persist(reason: 'admin_trainer_revoked');
    final client = _client;
    if (client != null) {
      try {
        await client.from('invited_coaches').delete().eq('email', normalized);
        await syncFromSupabase();
      } catch (e) {
        debugPrint('AdminService.revokeTrainerInvite notice: $e');
      }
    }
  }

  /// Post a community post directly from Admin into the shared CommunityService feed
  static Future<void> publishAdminCommunityPost(String message) async {
    await CommunityService.createPost(
      content: message,
      postType: 'general',
      authorNameOverride: 'Unit 45 Admin',
      authorBadgeOverride: 'Club Owner · Admin',
      authorAvatarOverride: ProfileImageService.avatarNotifier.value,
    );
  }

  /// Schedule an internal gym agenda item or class synced with CoachStudioService
  static Future<void> addInternalSession({
    required String title,
    required String time,
    required String trainerName,
    required String dateStr,
  }) async {
    await CoachStudioService.addOrUpdateSession(
      CoachSession(
        id: 'admin_sess_${DateTime.now().millisecondsSinceEpoch}',
        time: time,
        memberIndex: 2,
        type: 'Group class',
        duration: '50 min',
        status: 'Scheduled',
        date: dateStr,
        clientName: 'Admin Scheduled',
        title: title,
        instructor: trainerName,
      ),
    );
  }

  /// Publish a client-visible class directly from Admin
  static Future<void> publishClassSession({
    required String title,
    required String trainerName,
    required String scheduledDate,
    required String time,
    required int durationMinutes,
    required int capacity,
  }) async {
    await GymClassesService.postClass(
      GymClassItem(
        id: 'cls_admin_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        instructor: trainerName,
        category: 'Class',
        categoryTag: 'Strength',
        time: time,
        durationMinutes: durationMinutes,
        intensity: 'High',
        caloriesBurn: '450–600 kcal',
        description: 'Official Unit 45 session scheduled by Club Administration.',
        availableSlots: [time],
        imageTag: 'strength',
        maxCapacity: capacity,
        bookedCount: 0,
        scheduledDate: scheduledDate,
      ),
    );
  }

  // ==================== Seed Data ====================

  static final List<AdminMemberRecord> _seedMembers = [
    const AdminMemberRecord(
      id: 'm_0',
      name: 'Anagh Sanil',
      plan: 'Monthly',
      expiryDate: '30 Dec 2026',
      status: 'Active',
      assignedTrainer: '',
      phone: '+91 98765 43210',
      gymBranch: GymBranches.vyttila,
      daysSinceLastVisit: 0,
      lastVisitDate: 'Today',
    ),
    const AdminMemberRecord(
      id: 'm_1',
      name: 'Anu Nair',
      plan: 'Monthly',
      expiryDate: '30 Nov 2026',
      status: 'Expiring soon',
      assignedTrainer: '',
      phone: '+91 98451 22310',
      gymBranch: GymBranches.vyttila,
      daysSinceLastVisit: 1,
      lastVisitDate: '27 Nov 2026',
    ),
    const AdminMemberRecord(
      id: 'm_2',
      name: 'Dev Menon',
      plan: 'Quarterly',
      expiryDate: '2 Dec 2026',
      status: 'Expiring soon',
      assignedTrainer: 'Alex Rivera',
      phone: '+91 98470 55112',
      gymBranch: GymBranches.mgRoad,
      daysSinceLastVisit: 1,
      lastVisitDate: '27 Nov 2026',
    ),
    const AdminMemberRecord(
      id: 'm_3',
      name: 'Meera Das',
      plan: 'Annual',
      expiryDate: '4 Dec 2026',
      status: 'Expiring soon',
      assignedTrainer: '',
      phone: '+91 98950 77881',
      gymBranch: GymBranches.mgRoad,
      daysSinceLastVisit: 2,
      lastVisitDate: '26 Nov 2026',
    ),
    const AdminMemberRecord(
      id: 'm_4',
      name: 'Arjun Rao',
      plan: 'Monthly',
      expiryDate: '30 Dec 2026',
      status: 'Active',
      assignedTrainer: '',
      phone: '+91 97440 31098',
      gymBranch: GymBranches.vyttila,
      daysSinceLastVisit: 0,
      lastVisitDate: 'Today',
    ),
    const AdminMemberRecord(
      id: 'm_5',
      name: 'Diya John',
      plan: 'Quarterly',
      expiryDate: '13 Dec 2026',
      status: 'Active',
      assignedTrainer: 'Alex Rivera',
      phone: '+91 99471 80412',
      gymBranch: GymBranches.mgRoad,
      daysSinceLastVisit: 0,
      lastVisitDate: 'Today',
    ),
    const AdminMemberRecord(
      id: 'm_6',
      name: 'Riya Thomas',
      plan: 'Annual',
      expiryDate: '25 Nov 2026',
      status: 'Expired',
      assignedTrainer: '',
      phone: '+91 98462 11902',
      gymBranch: GymBranches.vyttila,
      daysSinceLastVisit: 32,
      lastVisitDate: '27 Oct 2026',
    ),
  ];

  static final List<AdminStaffMember> _seedStaff = [];

  static final List<AdminTransaction> _seedTransactions = [
    const AdminTransaction(
      id: 'tx_1',
      invoiceNumber: 'U45-00029',
      memberName: 'Arjun Rao',
      source: 'Membership',
      description: 'Membership payment',
      date: '28 Nov 2026',
      timestamp: '28 Nov 2026, 09:30 AM',
      status: 'Received',
      amount: 2500,
      isToday: true,
    ),
    const AdminTransaction(
      id: 'tx_2',
      invoiceNumber: 'U45-00028',
      memberName: 'Dev Menon',
      source: 'PT',
      description: 'PT payment',
      date: '27 Nov 2026',
      timestamp: '27 Nov 2026, 04:15 PM',
      status: 'Received',
      amount: 12600,
    ),
    const AdminTransaction(
      id: 'tx_3',
      invoiceNumber: 'U45-00027',
      memberName: 'Anu Nair',
      source: 'Store',
      description: 'Store purchase · Whey & Bands',
      date: '26 Nov 2026',
      timestamp: '26 Nov 2026, 11:45 AM',
      status: 'Received',
      amount: 6300,
    ),
  ];

  static final List<AdminWorkItem> _seedWorkItems = [
    const AdminWorkItem(
      id: 'wi_1',
      title: 'Cable station inspection',
      type: 'Maintenance',
      location: 'Strength floor',
      dueDate: '28 Nov 2026',
    ),
    const AdminWorkItem(
      id: 'wi_2',
      title: 'Replace studio mat',
      type: 'Member feedback',
      location: 'Studio',
      dueDate: '30 Nov 2026',
    ),
  ];

  static final List<AdminInventoryProduct> _seedInventory = [
    const AdminInventoryProduct(
      id: 'inv_1',
      name: 'Resistance band',
      stock: 3,
      lowStockThreshold: 5,
      unitPrice: 450,
      supplierName: 'Kochi Fitness Supply',
    ),
    const AdminInventoryProduct(
      id: 'inv_2',
      name: 'Unit 45 Whey Isolate (1 kg)',
      stock: 14,
      lowStockThreshold: 4,
      unitPrice: 3200,
      supplierName: 'Kochi Fitness Supply',
    ),
    const AdminInventoryProduct(
      id: 'inv_3',
      name: 'Lifting Straps Pro',
      stock: 9,
      lowStockThreshold: 3,
      unitPrice: 650,
      supplierName: 'Kochi Fitness Supply',
    ),
  ];

  static final List<AdminSupplier> _seedSuppliers = [
    const AdminSupplier(
      id: 'sup_1',
      name: 'Kochi Fitness Supply',
      contact: '+91 98450 99887',
      category: 'Gear & Supplements',
    ),
  ];

  static final List<String> _seedInvitedTrainerEmails = [];

  static final List<AdminCampaignDraft> _seedCampaigns = [];

  static final List<AdminPromoOffer> _seedOffers = [];

  static final List<AdminCheckInRecord> _seedCheckIns = [
    const AdminCheckInRecord(id: 'c_1', memberName: 'Anu Nair', zone: 'Strength floor', time: '06:10'),
    const AdminCheckInRecord(id: 'c_2', memberName: 'Dev Menon', zone: 'Cardio zone', time: '07:15'),
    const AdminCheckInRecord(id: 'c_3', memberName: 'Meera Das', zone: 'Studio', time: '08:20'),
    const AdminCheckInRecord(id: 'c_4', memberName: 'Arjun Rao', zone: 'Strength floor', time: '08:45'),
    const AdminCheckInRecord(id: 'c_5', memberName: 'Diya John', zone: 'Cardio zone', time: '10:05'),
  ];
}
