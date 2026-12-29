import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MemberEnrollmentSnapshot {
  final String id;
  final String packageType;
  final DateTime? admissionDate;
  final DateTime? joiningDate;
  final DateTime? expiryDate;
  final String trainerName;
  final int freezeDays;
  final String gymBranch;

  const MemberEnrollmentSnapshot({
    required this.id,
    required this.packageType,
    this.admissionDate,
    this.joiningDate,
    this.expiryDate,
    this.trainerName = '',
    this.freezeDays = 0,
    this.gymBranch = 'Vyttila',
  });

  bool get isPending => packageType.trim().toLowerCase().contains('pending');

  factory MemberEnrollmentSnapshot.fromMap(Map<String, dynamic> map) {
    DateTime? parseDt(dynamic raw) {
      if (raw == null) return null;
      final str = raw.toString().trim();
      if (str.isEmpty) return null;
      return DateTime.tryParse(str);
    }

    return MemberEnrollmentSnapshot(
      id: map['id']?.toString() ?? '',
      packageType: (map['package_type']?.toString() ?? 'Monthly').trim(),
      admissionDate: parseDt(map['admission_date']),
      joiningDate: parseDt(map['joining_date']),
      expiryDate: parseDt(map['expiry_date']),
      trainerName: (map['trainer_name']?.toString() ?? '').trim(),
      freezeDays: (map['freeze_days'] as num?)?.toInt() ?? 0,
      gymBranch: (map['gym_branch']?.toString() ?? 'Vyttila').trim(),
    );
  }
}

class MembershipService {
  static SupabaseClient? get _client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  /// Infers membership tier ('basic', 'pro', 'elite') from a Unit 45 package string.
  /// - Any 'ELITE' package -> 'elite'
  /// - Any non-elite 'PT' or 'PRO' package -> 'pro'
  /// - All gym-only packages (1M, 3M, 6M, 9M, 12M, 13M GYM) -> 'basic'
  static String inferTierFromPackage(String packageType) {
    final lower = packageType.toLowerCase();
    if (lower.contains('elite')) return 'elite';
    if (lower.contains('pro') || RegExp(r'\bpt\b').hasMatch(lower)) {
      return 'pro';
    }
    return 'basic';
  }

  /// Infers billing period ('monthly', 'quarterly', 'yearly') from a Unit 45 package string.
  static String inferBillingPeriodFromPackage(String packageType) {
    final lower = packageType.toLowerCase();
    final match = RegExp(r'(\d+)\s*(?:m|month|months)\b').firstMatch(lower);
    final months = int.tryParse(match?.group(1) ?? '') ?? 0;
    if (months >= 12 || lower.contains('annual') || lower.contains('year')) {
      return 'yearly';
    }
    if (months >= 3 || lower.contains('quarter')) {
      return 'quarterly';
    }
    return 'monthly';
  }

  static final ValueNotifier<MemberEnrollmentSnapshot?>
      activeEnrollmentNotifier = ValueNotifier<MemberEnrollmentSnapshot?>(null);

  /// Calculate renewal date based on billing period
  static DateTime calculateRenewalDate(String billingPeriod, [DateTime? fromDate]) {
    final base = fromDate ?? DateTime.now();
    final cleanPeriod = billingPeriod.toLowerCase();
    if (cleanPeriod == 'yearly' || cleanPeriod == 'annual') {
      return base.add(const Duration(days: 365));
    }
    if (cleanPeriod == 'quarterly') {
      return base.add(const Duration(days: 90));
    }
    return base.add(const Duration(days: 30));
  }

  /// Helper returning standard duration for a billing period
  static Duration durationForPeriod(String billingPeriod) {
    final cleanPeriod = billingPeriod.toLowerCase();
    if (cleanPeriod == 'yearly' || cleanPeriod == 'annual') {
      return const Duration(days: 365);
    }
    if (cleanPeriod == 'quarterly') {
      return const Duration(days: 90);
    }
    return const Duration(days: 30);
  }

  /// Reactive notifier holding the user's active tier ('basic', 'pro', 'elite')
  static final ValueNotifier<String> currentTierNotifier =
      ValueNotifier<String>('basic');

  /// Reactive notifier holding active billing period ('monthly', 'quarterly', 'yearly')
  static final ValueNotifier<String> currentBillingPeriodNotifier =
      ValueNotifier<String>('monthly');

  /// Reactive notifier holding the membership renewal / expiration date
  static final ValueNotifier<DateTime> renewalDateNotifier =
      ValueNotifier<DateTime>(calculateRenewalDate('monthly'));

  /// Reactive notifier holding whether the membership is temporarily frozen / paused
  static final ValueNotifier<bool> isFrozenNotifier =
      ValueNotifier<bool>(false);

  /// Reactive notifier holding the date until which membership is frozen
  static final ValueNotifier<DateTime?> frozenUntilNotifier =
      ValueNotifier<DateTime?>(null);

  /// Reactive notifier holding the reason for freezing
  static final ValueNotifier<String?> freezeReasonNotifier =
      ValueNotifier<String?>(null);

  /// Concurrency lock to prevent onAuthStateChange from overwriting active upgrades
  static bool _isUpdatingLocally = false;

  static String get currentTier => currentTierNotifier.value;
  static String get currentBillingPeriod => currentBillingPeriodNotifier.value;

  static DateTime get renewalDate => renewalDateNotifier.value;
  static bool get isFrozen => isFrozenNotifier.value;
  static DateTime? get frozenUntil => frozenUntilNotifier.value;
  static String? get freezeReason => freezeReasonNotifier.value;

  static bool get isBasic => currentTier == 'basic';
  static bool get isPro => currentTier == 'pro';
  static bool get isElite => currentTier == 'elite';
  static bool get isProOrElite => currentTier == 'pro' || currentTier == 'elite';

  /// Calculate calendar days remaining until next renewal (midnight-to-midnight)
  static int get daysRemaining {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = renewalDateNotifier.value;
    final targetDay = DateTime(target.year, target.month, target.day);
    final diff = targetDay.difference(today).inDays;
    return diff < 0 ? 0 : diff;
  }

  /// Calculate calendar days remaining in the freeze period (midnight-to-midnight)
  static int get frozenDaysRemaining {
    if (frozenUntilNotifier.value == null) return 0;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = frozenUntilNotifier.value!;
    final targetDay = DateTime(target.year, target.month, target.day);
    final diff = targetDay.difference(today).inDays;
    return diff < 0 ? 0 : diff;
  }

  /// Formatted month and day (e.g. "Dec 14")
  static String formatMonthDay(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[dt.month - 1]} ${dt.day}';
  }

  /// Formatted renewal countdown string
  static String get renewalSummary {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = renewalDateNotifier.value;
    final targetDay = DateTime(target.year, target.month, target.day);
    final diff = targetDay.difference(today).inDays;
    final dateStr = formatMonthDay(target);

    if (diff < 0) return 'Expired ($dateStr)';
    if (diff == 0) return 'Renews today';
    if (diff == 1) return 'Renews tomorrow ($dateStr)';
    return 'Renews in $diff days ($dateStr)';
  }

  /// Returns user-friendly title for the active tier
  static String tierDisplayName(String tier) {
    switch (tier.toLowerCase()) {
      case 'pro':
        return 'Pro Member';
      case 'elite':
        return 'Elite Member';
      case 'basic':
      default:
        return 'Basic Member';
    }
  }

  /// Badge text for profile header
  static String tierBadgeText(String tier) {
    switch (tier.toLowerCase()) {
      case 'pro':
        return 'Pro Member';
      case 'elite':
        return 'Elite VIP';
      case 'basic':
      default:
        return 'Active Member';
    }
  }

  /// Badge icon for profile header
  static IconData tierBadgeIcon(String tier) {
    switch (tier.toLowerCase()) {
      case 'pro':
        return Icons.workspace_premium;
      case 'elite':
        return Icons.diamond;
      case 'basic':
      default:
        return Icons.circle;
    }
  }

  /// Badge background color
  static Color tierBadgeBgColor(String tier) {
    switch (tier.toLowerCase()) {
      case 'pro':
        return const Color(0xFFEDE9FE);
      case 'elite':
        return const Color(0xFFFEF3C7);
      case 'basic':
      default:
        return const Color(0xFFF5E8FF);
    }
  }

  /// Badge text and icon color
  static Color tierBadgeTextColor(String tier) {
    switch (tier.toLowerCase()) {
      case 'pro':
        return const Color(0xFF7C3AED);
      case 'elite':
        return const Color(0xFFB45309);
      case 'basic':
      default:
        return const Color(0xFF6D28D9);
    }
  }

  /// Helper to persist local membership state to SharedPreferences
  static Future<void> _persistLocalState({
    required String tier,
    required String billingPeriod,
    required DateTime renewalDate,
    DateTime? updatedAt,
    bool? isFrozen,
    DateTime? frozenUntil,
    String? freezeReason,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final user = _client?.auth.currentUser;
      final userId = user?.id;
      final updateIso = (updatedAt ?? DateTime.now()).toIso8601String();

      await prefs.setString('u45_membership_tier', tier);
      await prefs.setString('u45_billing_period', billingPeriod);
      await prefs.setString('u45_renewal_date', renewalDate.toIso8601String());
      await prefs.setString('u45_membership_updated_at', updateIso);

      if (userId != null) {
        await prefs.setString('u45_membership_tier_$userId', tier);
        await prefs.setString('u45_billing_period_$userId', billingPeriod);
        await prefs.setString('u45_renewal_date_$userId', renewalDate.toIso8601String());
        await prefs.setString('u45_membership_updated_at_$userId', updateIso);
      }

      if (isFrozen != null) {
        await prefs.setBool('u45_is_frozen', isFrozen);
        if (userId != null) await prefs.setBool('u45_is_frozen_$userId', isFrozen);
      }
      if (frozenUntil != null) {
        await prefs.setString('u45_frozen_until', frozenUntil.toIso8601String());
        if (userId != null) {
          await prefs.setString('u45_frozen_until_$userId', frozenUntil.toIso8601String());
        }
      }
      if (freezeReason != null) {
        await prefs.setString('u45_freeze_reason', freezeReason);
        if (userId != null) {
          await prefs.setString('u45_freeze_reason_$userId', freezeReason);
        }
      }
    } catch (e) {
      debugPrint('MembershipService._persistLocalState notice: $e');
    }
  }

  /// Initialize and load membership from Supabase & SharedPreferences
  static Future<void> initialize() async {
    await _loadFromLocalSession();

    // Listen to auth changes so membership stays in sync on login/logout
    _client?.auth.onAuthStateChange.listen((data) async {
      if (_isUpdatingLocally) return; // Prevent overwriting during active upgrade

      if (data.session != null) {
        await _loadFromLocalSession();
        await fetchRemoteMembership();
      } else {
        currentTierNotifier.value = 'basic';
        currentBillingPeriodNotifier.value = 'monthly';
        renewalDateNotifier.value = calculateRenewalDate('monthly');
        isFrozenNotifier.value = false;
        frozenUntilNotifier.value = null;
        freezeReasonNotifier.value = null;
        activeEnrollmentNotifier.value = null;
      }
    });

    await fetchRemoteMembership();
  }

  /// Quick load from local user metadata & SharedPreferences
  static Future<void> _loadFromLocalSession() async {
    if (_isUpdatingLocally) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final user = _client?.auth.currentUser;
      final userId = user?.id;

      final List<_MembershipCandidate> localCandidates = [];

      // A. Local SharedPreferences (User scoped)
      if (userId != null) {
        final tier = prefs.getString('u45_membership_tier_$userId');
        final period = prefs.getString('u45_billing_period_$userId') ?? 'monthly';
        final renewalStr = prefs.getString('u45_renewal_date_$userId');
        final updatedStr = prefs.getString('u45_membership_updated_at_$userId');
        final isFrozen = prefs.getBool('u45_is_frozen_$userId') ?? false;
        final fUntilStr = prefs.getString('u45_frozen_until_$userId');
        final reason = prefs.getString('u45_freeze_reason_$userId');

        if (tier != null && tier.isNotEmpty) {
          final cleanPeriod = period.toLowerCase();
          final renewal = DateTime.tryParse(renewalStr ?? '') ?? calculateRenewalDate(cleanPeriod);
          final updated = DateTime.tryParse(updatedStr ?? '') ??
              renewal.subtract(durationForPeriod(cleanPeriod));

          localCandidates.add(
            _MembershipCandidate(
              source: 'local_prefs_user',
              tier: tier.toLowerCase(),
              billingPeriod: cleanPeriod,
              renewalDate: renewal,
              updatedAt: updated,
              isFrozen: isFrozen,
              frozenUntil: fUntilStr != null ? DateTime.tryParse(fUntilStr) : null,
              freezeReason: reason,
            ),
          );
        }
      }

      // B. User metadata from Auth session
      if (user != null) {
        final metaTier = user.userMetadata?['membership_tier'] as String?;
        final metaPeriod = (user.userMetadata?['billing_period'] as String?) ?? 'monthly';
        final metaRenewalStr = user.userMetadata?['renewal_date'] as String?;
        final metaUpdatedStr = user.userMetadata?['membership_updated_at'] as String?;
        final metaFrozen = (user.userMetadata?['is_frozen'] as bool?) ?? false;
        final metaFUntilStr = user.userMetadata?['frozen_until'] as String?;
        final metaReason = user.userMetadata?['freeze_reason'] as String?;

        if (metaTier != null && metaTier.isNotEmpty) {
          final cleanPeriod = metaPeriod.toLowerCase();
          final renewal = DateTime.tryParse(metaRenewalStr ?? '') ?? calculateRenewalDate(cleanPeriod);
          final updated = DateTime.tryParse(metaUpdatedStr ?? '') ??
              renewal.subtract(durationForPeriod(cleanPeriod));

          localCandidates.add(
            _MembershipCandidate(
              source: 'user_metadata_session',
              tier: metaTier.toLowerCase(),
              billingPeriod: cleanPeriod,
              renewalDate: renewal,
              updatedAt: updated,
              isFrozen: metaFrozen,
              frozenUntil: metaFUntilStr != null ? DateTime.tryParse(metaFUntilStr) : null,
              freezeReason: metaReason,
            ),
          );
        }
      }

      // C. Legacy Global SharedPreferences fallback
      if (localCandidates.isEmpty) {
        final gTier = prefs.getString('u45_membership_tier');
        final gPeriod = prefs.getString('u45_billing_period') ?? 'monthly';
        final gRenewalStr = prefs.getString('u45_renewal_date');
        final gUpdatedStr = prefs.getString('u45_membership_updated_at');

        if (gTier != null && gTier.isNotEmpty) {
          final cleanPeriod = gPeriod.toLowerCase();
          final renewal = DateTime.tryParse(gRenewalStr ?? '') ?? calculateRenewalDate(cleanPeriod);
          final updated = DateTime.tryParse(gUpdatedStr ?? '') ??
              renewal.subtract(durationForPeriod(cleanPeriod));

          localCandidates.add(
            _MembershipCandidate(
              source: 'local_prefs_global',
              tier: gTier.toLowerCase(),
              billingPeriod: cleanPeriod,
              renewalDate: renewal,
              updatedAt: updated,
            ),
          );
        }
      }

      if (localCandidates.isNotEmpty) {
        localCandidates.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        final best = localCandidates.first;

        currentTierNotifier.value = best.tier;
        currentBillingPeriodNotifier.value = best.billingPeriod;
        renewalDateNotifier.value = best.renewalDate;
        isFrozenNotifier.value = best.isFrozen;
        frozenUntilNotifier.value = best.frozenUntil;
        freezeReasonNotifier.value = best.freezeReason;
      }
    } catch (e) {
      debugPrint('MembershipService._loadFromLocalSession notice: $e');
    }
  }

  /// Authoritatively fetch and resolve membership from all sources using timestamp comparison:
  /// 1. Payments table (`created_at`)
  /// 2. User memberships table (`updated_at` or `created_at`)
  /// 3. Supabase Auth user metadata (`membership_updated_at`)
  /// 4. User-scoped local preferences (`u45_membership_updated_at_$userId`)
  /// The most recent authoritative record wins and is synchronized across all layers!
  static Future<void> fetchRemoteMembership() async {
    if (_isUpdatingLocally) return;

    final user = _client?.auth.currentUser;
    if (user == null || _client == null) return;

    final List<_MembershipCandidate> candidates = [];

    // 0. Claim & fetch structured enrollment from `member_enrollments`
    try {
      Map<String, dynamic>? enrollmentRow;
      try {
        final claimed = await _client!.rpc('claim_my_enrollment');
        if (claimed is List && claimed.isNotEmpty) {
          enrollmentRow = Map<String, dynamic>.from(claimed.first as Map);
        }
      } catch (_) {}

      enrollmentRow ??= await _client!
          .from('member_enrollments')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (enrollmentRow != null) {
        final snap = MemberEnrollmentSnapshot.fromMap(enrollmentRow);
        activeEnrollmentNotifier.value = snap;

        if (!snap.isPending) {
          final period = inferBillingPeriodFromPackage(snap.packageType);
          final tier = inferTierFromPackage(snap.packageType);
          final renewal = snap.expiryDate ??
              calculateRenewalDate(period, snap.joiningDate ?? snap.admissionDate);
          final updatedAt = DateTime.tryParse(
                (enrollmentRow['updated_at'] ?? enrollmentRow['created_at'])
                        ?.toString() ??
                    '',
              ) ??
              DateTime.now();

          candidates.add(
            _MembershipCandidate(
              source: 'member_enrollments',
              tier: tier,
              billingPeriod: period,
              renewalDate: renewal,
              updatedAt: updatedAt,
              isFrozen: snap.freezeDays > 0,
              freezeReason: snap.freezeDays > 0
                  ? '${snap.freezeDays} days freeze on plan'
                  : null,
            ),
          );
        }
      } else {
        activeEnrollmentNotifier.value = null;
      }
    } catch (e) {
      debugPrint('Notice: member_enrollments check in fetchRemoteMembership: $e');
    }

    // 1. Candidate from `payments` table
    try {
      final latestPayment = await _client!
          .from('payments')
          .select('tier, billing_period, created_at')
          .eq('user_id', user.id)
          .eq('status', 'success')
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (latestPayment != null) {
        final paymentTier = latestPayment['tier'] as String?;
        final paymentPeriod = latestPayment['billing_period'] as String?;
        final createdAtStr = latestPayment['created_at'] as String?;

        if (paymentTier != null && paymentTier.isNotEmpty) {
          final cleanPeriod = paymentPeriod?.toLowerCase() ?? 'monthly';
          final paymentDate = DateTime.tryParse(createdAtStr ?? '') ?? DateTime(2026, 1, 1);
          final renewal = calculateRenewalDate(cleanPeriod, paymentDate);

          candidates.add(
            _MembershipCandidate(
              source: 'payments',
              tier: paymentTier.toLowerCase(),
              billingPeriod: cleanPeriod,
              renewalDate: renewal,
              updatedAt: paymentDate,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Notice: payments check in fetchRemoteMembership: $e');
    }

    // 2. Candidate from `user_memberships` table
    try {
      final data = await _client!
          .from('user_memberships')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();

      if (data != null) {
        final tier = data['tier'] as String?;
        final period = data['billing_period'] as String? ?? 'monthly';
        final renewalStr = data['renewal_date'] as String?;
        final updatedStr = (data['updated_at'] ?? data['created_at']) as String?;
        final isFrozen = data['is_frozen'] as bool? ?? false;
        final fUntilStr = data['frozen_until'] as String?;
        final freezeReason = data['freeze_reason'] as String?;

        if (tier != null && tier.isNotEmpty) {
          final cleanPeriod = period.toLowerCase();
          final renewal = DateTime.tryParse(renewalStr ?? '') ?? calculateRenewalDate(cleanPeriod);
          final updated = DateTime.tryParse(updatedStr ?? '') ??
              renewal.subtract(durationForPeriod(cleanPeriod));

          candidates.add(
            _MembershipCandidate(
              source: 'user_memberships',
              tier: tier.toLowerCase(),
              billingPeriod: cleanPeriod,
              renewalDate: renewal,
              updatedAt: updated,
              isFrozen: isFrozen,
              frozenUntil: fUntilStr != null ? DateTime.tryParse(fUntilStr) : null,
              freezeReason: freezeReason,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Notice: user_memberships check in fetchRemoteMembership: $e');
    }

    // 3. Candidate from Supabase Auth `userMetadata`
    final metaTier = user.userMetadata?['membership_tier'] as String?;
    if (metaTier != null && metaTier.isNotEmpty) {
      final metaPeriod = (user.userMetadata?['billing_period'] as String?) ?? 'monthly';
      final metaRenewalStr = user.userMetadata?['renewal_date'] as String?;
      final metaUpdatedStr = user.userMetadata?['membership_updated_at'] as String?;
      final metaFrozen = (user.userMetadata?['is_frozen'] as bool?) ?? false;
      final metaFUntilStr = user.userMetadata?['frozen_until'] as String?;
      final metaReason = user.userMetadata?['freeze_reason'] as String?;

      final cleanPeriod = metaPeriod.toLowerCase();
      final renewal = DateTime.tryParse(metaRenewalStr ?? '') ?? calculateRenewalDate(cleanPeriod);
      final updated = DateTime.tryParse(metaUpdatedStr ?? '') ??
          renewal.subtract(durationForPeriod(cleanPeriod));

      candidates.add(
        _MembershipCandidate(
          source: 'user_metadata',
          tier: metaTier.toLowerCase(),
          billingPeriod: cleanPeriod,
          renewalDate: renewal,
          updatedAt: updated,
          isFrozen: metaFrozen,
          frozenUntil: metaFUntilStr != null ? DateTime.tryParse(metaFUntilStr) : null,
          freezeReason: metaReason,
        ),
      );
    }

    // 4. Candidate from user-scoped local SharedPreferences
    try {
      final prefs = await SharedPreferences.getInstance();
      final localTier = prefs.getString('u45_membership_tier_${user.id}');
      if (localTier != null && localTier.isNotEmpty) {
        final localPeriod = prefs.getString('u45_billing_period_${user.id}') ?? 'monthly';
        final localRenewalStr = prefs.getString('u45_renewal_date_${user.id}');
        final localUpdatedStr = prefs.getString('u45_membership_updated_at_${user.id}');
        final localFrozen = prefs.getBool('u45_is_frozen_${user.id}') ?? false;
        final fUntilStr = prefs.getString('u45_frozen_until_${user.id}');
        final localReason = prefs.getString('u45_freeze_reason_${user.id}');

        final cleanPeriod = localPeriod.toLowerCase();
        final renewal = DateTime.tryParse(localRenewalStr ?? '') ?? calculateRenewalDate(cleanPeriod);
        final updated = DateTime.tryParse(localUpdatedStr ?? '') ??
            renewal.subtract(durationForPeriod(cleanPeriod));

        candidates.add(
          _MembershipCandidate(
            source: 'local_prefs_user',
            tier: localTier.toLowerCase(),
            billingPeriod: cleanPeriod,
            renewalDate: renewal,
            updatedAt: updated,
            isFrozen: localFrozen,
            frozenUntil: fUntilStr != null ? DateTime.tryParse(fUntilStr) : null,
            freezeReason: localReason,
          ),
        );
      }
    } catch (e) {
      debugPrint('Notice: local prefs check in fetchRemoteMembership: $e');
    }

    if (candidates.isEmpty) return;

    // Prioritize authoritative admin-managed `member_enrollments` (plan + DOE)
    // whenever present, then sort remaining candidates by updatedAt descending.
    candidates.sort((a, b) {
      if (a.source == 'member_enrollments' && b.source != 'member_enrollments') {
        return -1;
      }
      if (b.source == 'member_enrollments' && a.source != 'member_enrollments') {
        return 1;
      }
      final diff = b.updatedAt.difference(a.updatedAt).inSeconds;
      if (diff.abs() <= 2) {
        final priority = {
          'member_enrollments': 5,
          'user_metadata': 4,
          'user_memberships': 3,
          'payments': 2,
          'local_prefs_user': 1,
        };
        final pA = priority[a.source] ?? 0;
        final pB = priority[b.source] ?? 0;
        return pB.compareTo(pA);
      }
      return b.updatedAt.compareTo(a.updatedAt);
    });

    final winner = candidates.first;
    debugPrint(
      'Membership authoritative winner: ${winner.source} -> '
      'tier: ${winner.tier}, period: ${winner.billingPeriod}, '
      'renewal: ${winner.renewalDate}, updated: ${winner.updatedAt}',
    );

    // Apply authoritative winner to reactive notifiers
    currentTierNotifier.value = winner.tier;
    currentBillingPeriodNotifier.value = winner.billingPeriod;
    renewalDateNotifier.value = winner.renewalDate;
    isFrozenNotifier.value = winner.isFrozen;
    frozenUntilNotifier.value = winner.frozenUntil;
    freezeReasonNotifier.value = winner.freezeReason;

    // Synchronize to local SharedPreferences
    await _persistLocalState(
      tier: winner.tier,
      billingPeriod: winner.billingPeriod,
      renewalDate: winner.renewalDate,
      updatedAt: winner.updatedAt,
      isFrozen: winner.isFrozen,
      frozenUntil: winner.frozenUntil,
      freezeReason: winner.freezeReason,
    );

    // If metadata was older or missing values, sync winner to userMetadata
    if (winner.source != 'user_metadata' && _client != null) {
      try {
        await _client!.auth.updateUser(
          UserAttributes(data: {
            'membership_tier': winner.tier,
            'billing_period': winner.billingPeriod,
            'renewal_date': winner.renewalDate.toIso8601String(),
            'membership_updated_at': winner.updatedAt.toIso8601String(),
            'is_frozen': winner.isFrozen,
            'frozen_until': winner.frozenUntil?.toIso8601String(),
            'freeze_reason': winner.freezeReason,
          }),
        );
      } catch (e) {
        debugPrint('Notice: sync winner to userMetadata: $e');
      }
    }
  }

  /// Upgrade or change membership plan with immediate renewal calculation and persistence
  static Future<bool> upgradeMembership({
    required String tier,
    required String billingPeriod,
    DateTime? customRenewalDate,
  }) async {
    final cleanTier = tier.toLowerCase();
    final cleanPeriod = billingPeriod.toLowerCase();
    final now = DateTime.now();

    // Lock out race conditions from auth events
    _isUpdatingLocally = true;

    // Calculate new accurate renewal date based on billing period.
    // If extending the current active tier and current renewal date is in the future,
    // push renewal forward from the existing expiration date so no days are lost!
    final isExtendingActive = currentTierNotifier.value == cleanTier &&
        renewalDateNotifier.value.isAfter(now);
    final baseDate = isExtendingActive ? renewalDateNotifier.value : now;
    final newRenewalDate = customRenewalDate ?? calculateRenewalDate(cleanPeriod, baseDate);

    // Optimistically update local state immediately
    currentTierNotifier.value = cleanTier;
    currentBillingPeriodNotifier.value = cleanPeriod;
    renewalDateNotifier.value = newRenewalDate;
    isFrozenNotifier.value = false;
    frozenUntilNotifier.value = null;
    freezeReasonNotifier.value = null;

    // Persist to local storage with current timestamp
    await _persistLocalState(
      tier: cleanTier,
      billingPeriod: cleanPeriod,
      renewalDate: newRenewalDate,
      updatedAt: now,
      isFrozen: false,
    );

    final user = _client?.auth.currentUser;
    if (user != null && _client != null) {
      final payload = {
        'user_id': user.id,
        'tier': cleanTier,
        'billing_period': cleanPeriod,
        'is_active': true,
        'renewal_date': newRenewalDate.toIso8601String(),
        'is_frozen': false,
        'frozen_until': null,
        'freeze_reason': null,
        'updated_at': now.toIso8601String(),
      };

      // 1. Persist to Supabase Database Table `user_memberships`
      try {
        await _client!.from('user_memberships').upsert(payload, onConflict: 'user_id');
      } catch (e) {
        debugPrint('user_memberships upsert failed, trying direct update: $e');
        try {
          await _client!.from('user_memberships').update(payload).eq('user_id', user.id);
        } catch (_) {}
      }

      // 2. Persist to Auth User Metadata
      try {
        await _client!.auth.updateUser(
          UserAttributes(data: {
            'membership_tier': cleanTier,
            'billing_period': cleanPeriod,
            'renewal_date': newRenewalDate.toIso8601String(),
            'membership_updated_at': now.toIso8601String(),
            'is_frozen': false,
            'frozen_until': null,
            'freeze_reason': null,
          }),
        );
      } catch (e) {
        debugPrint('Failed to update auth metadata: $e');
      }
    }

    // Re-assert in case any background listener fired
    currentTierNotifier.value = cleanTier;
    currentBillingPeriodNotifier.value = cleanPeriod;
    renewalDateNotifier.value = newRenewalDate;

    // Release lock after delay
    Future.delayed(const Duration(seconds: 4), () {
      _isUpdatingLocally = false;
    });

    return true;
  }

  /// Temporarily freezes / pauses the gym membership
  static Future<bool> freezeMembership({
    required int days,
    required String reason,
  }) async {
    final now = DateTime.now();
    isFrozenNotifier.value = true;
    final until = now.add(Duration(days: days));
    frozenUntilNotifier.value = until;
    freezeReasonNotifier.value = reason;

    // Push the renewal date forward by the frozen duration so no days are lost!
    renewalDateNotifier.value = renewalDateNotifier.value.add(Duration(days: days));

    await _persistLocalState(
      tier: currentTier,
      billingPeriod: currentBillingPeriod,
      renewalDate: renewalDateNotifier.value,
      updatedAt: now,
      isFrozen: true,
      frozenUntil: until,
      freezeReason: reason,
    );

    try {
      final user = _client?.auth.currentUser;
      if (user != null && _client != null) {
        final payload = {
          'is_frozen': true,
          'frozen_until': until.toIso8601String(),
          'freeze_reason': reason,
          'renewal_date': renewalDateNotifier.value.toIso8601String(),
          'updated_at': now.toIso8601String(),
        };

        // Persist to user metadata
        await _client!.auth.updateUser(
          UserAttributes(data: {
            ...payload,
            'membership_updated_at': now.toIso8601String(),
          }),
        );

        // Persist to user_memberships if exists
        try {
          await _client!.from('user_memberships').update(payload).eq('user_id', user.id);
        } catch (_) {}
      }
      return true;
    } catch (e) {
      debugPrint('MembershipService.freezeMembership notice: $e');
      return true;
    }
  }

  /// Resumes / unfreezes the gym membership immediately
  static Future<bool> unfreezeMembership() async {
    final now = DateTime.now();
    isFrozenNotifier.value = false;
    frozenUntilNotifier.value = null;
    freezeReasonNotifier.value = null;

    await _persistLocalState(
      tier: currentTier,
      billingPeriod: currentBillingPeriod,
      renewalDate: renewalDateNotifier.value,
      updatedAt: now,
      isFrozen: false,
    );

    try {
      final user = _client?.auth.currentUser;
      if (user != null && _client != null) {
        final payload = {
          'is_frozen': false,
          'frozen_until': null,
          'freeze_reason': null,
          'updated_at': now.toIso8601String(),
        };

        // Persist to user metadata
        await _client!.auth.updateUser(
          UserAttributes(data: {
            ...payload,
            'membership_updated_at': now.toIso8601String(),
          }),
        );

        // Persist to user_memberships if exists
        try {
          await _client!.from('user_memberships').update(payload).eq('user_id', user.id);
        } catch (_) {}
      }
      return true;
    } catch (e) {
      debugPrint('MembershipService.unfreezeMembership notice: $e');
      return true;
    }
  }
}

/// Candidate class to hold potential membership states across storage layers
class _MembershipCandidate {
  final String source;
  final String tier;
  final String billingPeriod;
  final DateTime renewalDate;
  final DateTime updatedAt;
  final bool isFrozen;
  final DateTime? frozenUntil;
  final String? freezeReason;

  _MembershipCandidate({
    required this.source,
    required this.tier,
    required this.billingPeriod,
    required this.renewalDate,
    required this.updatedAt,
    this.isFrozen = false,
    this.frozenUntil,
    this.freezeReason,
  });

  @override
  String toString() =>
      '_MembershipCandidate($source: tier=$tier, period=$billingPeriod, renewal=$renewalDate, updated=$updatedAt, frozen=$isFrozen)';
}
