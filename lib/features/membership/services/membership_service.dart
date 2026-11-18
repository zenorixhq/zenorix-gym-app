import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MembershipService {
  static final SupabaseClient _client = Supabase.instance.client;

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
    bool? isFrozen,
    DateTime? frozenUntil,
    String? freezeReason,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final user = _client.auth.currentUser;
      final userId = user?.id;

      await prefs.setString('u45_membership_tier', tier);
      await prefs.setString('u45_billing_period', billingPeriod);
      await prefs.setString('u45_renewal_date', renewalDate.toIso8601String());

      if (userId != null) {
        await prefs.setString('u45_membership_tier_$userId', tier);
        await prefs.setString('u45_billing_period_$userId', billingPeriod);
        await prefs.setString('u45_renewal_date_$userId', renewalDate.toIso8601String());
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
    _client.auth.onAuthStateChange.listen((data) async {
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
      }
    });

    await fetchRemoteMembership();
  }

  /// Quick load from local user metadata & SharedPreferences
  static Future<void> _loadFromLocalSession() async {
    if (_isUpdatingLocally) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final user = _client.auth.currentUser;
      final userId = user?.id;

      // 1. Check user-scoped SharedPreferences
      String? localTier;
      String? localPeriod;
      String? localRenewalStr;
      bool? localFrozen;
      String? localFrozenUntil;
      String? localReason;

      if (userId != null) {
        localTier = prefs.getString('u45_membership_tier_$userId');
        localPeriod = prefs.getString('u45_billing_period_$userId');
        localRenewalStr = prefs.getString('u45_renewal_date_$userId');
        localFrozen = prefs.getBool('u45_is_frozen_$userId');
        localFrozenUntil = prefs.getString('u45_frozen_until_$userId');
        localReason = prefs.getString('u45_freeze_reason_$userId');
      }

      // Fallback to legacy global preferences if user-scoped not present
      localTier ??= prefs.getString('u45_membership_tier');
      localPeriod ??= prefs.getString('u45_billing_period');
      localRenewalStr ??= prefs.getString('u45_renewal_date');

      if (localTier != null && localTier.isNotEmpty) {
        currentTierNotifier.value = localTier.toLowerCase();
      }
      if (localPeriod != null && localPeriod.isNotEmpty) {
        currentBillingPeriodNotifier.value = localPeriod.toLowerCase();
      }
      if (localRenewalStr != null) {
        final parsed = DateTime.tryParse(localRenewalStr);
        if (parsed != null) renewalDateNotifier.value = parsed;
      }
      if (localFrozen != null) isFrozenNotifier.value = localFrozen;
      if (localFrozenUntil != null) {
        frozenUntilNotifier.value = DateTime.tryParse(localFrozenUntil);
      }
      if (localReason != null) freezeReasonNotifier.value = localReason;

      // 2. Check user metadata from Supabase session
      if (user != null) {
        final metadataTier = user.userMetadata?['membership_tier'] as String?;
        if (metadataTier != null && metadataTier.isNotEmpty) {
          currentTierNotifier.value = metadataTier.toLowerCase();
        }
        final metadataPeriod = user.userMetadata?['billing_period'] as String?;
        if (metadataPeriod != null && metadataPeriod.isNotEmpty) {
          currentBillingPeriodNotifier.value = metadataPeriod.toLowerCase();
        }

        final isFrozen = user.userMetadata?['is_frozen'] as bool?;
        if (isFrozen != null) isFrozenNotifier.value = isFrozen;

        final frozenUntilStr = user.userMetadata?['frozen_until'] as String?;
        if (frozenUntilStr != null) {
          frozenUntilNotifier.value = DateTime.tryParse(frozenUntilStr);
        }

        final freezeReason = user.userMetadata?['freeze_reason'] as String?;
        if (freezeReason != null) freezeReasonNotifier.value = freezeReason;

        final renewalDateStr = user.userMetadata?['renewal_date'] as String?;
        if (renewalDateStr != null) {
          final parsed = DateTime.tryParse(renewalDateStr);
          if (parsed != null) renewalDateNotifier.value = parsed;
        }
      }
    } catch (e) {
      debugPrint('MembershipService._loadFromLocalSession notice: $e');
    }
  }

  /// Fetch latest membership from Supabase:
  /// 1. Check most recent verified payment from `payments` table
  /// 2. Check `user_memberships` table
  /// 3. Fallback to auth user metadata
  static Future<void> fetchRemoteMembership() async {
    if (_isUpdatingLocally) return;

    final user = _client.auth.currentUser;
    if (user == null) return;

    // 1. Check latest verified payment from payments table
    try {
      final latestPayment = await _client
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
          currentTierNotifier.value = paymentTier.toLowerCase();
        }
        if (paymentPeriod != null && paymentPeriod.isNotEmpty) {
          currentBillingPeriodNotifier.value = paymentPeriod.toLowerCase();
        }

        if (paymentPeriod != null && createdAtStr != null) {
          final paymentDate = DateTime.tryParse(createdAtStr);
          if (paymentDate != null) {
            renewalDateNotifier.value = calculateRenewalDate(
              paymentPeriod,
              paymentDate,
            );
          }
        }
      }
    } catch (e) {
      debugPrint('Notice: payments check in fetchRemoteMembership: $e');
    }

    // 2. Check user_memberships table
    try {
      final data = await _client
          .from('user_memberships')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();

      if (data != null) {
        final tier = data['tier'] as String?;
        final period = data['billing_period'] as String?;
        final renewalStr = data['renewal_date'] as String?;
        final isFrozen = data['is_frozen'] as bool?;
        final frozenUntilStr = data['frozen_until'] as String?;
        final freezeReason = data['freeze_reason'] as String?;

        if (tier != null && tier.isNotEmpty) {
          currentTierNotifier.value = tier.toLowerCase();
        }
        if (period != null && period.isNotEmpty) {
          currentBillingPeriodNotifier.value = period.toLowerCase();
        }
        if (renewalStr != null) {
          final parsed = DateTime.tryParse(renewalStr);
          if (parsed != null) renewalDateNotifier.value = parsed;
        }
        if (isFrozen != null) isFrozenNotifier.value = isFrozen;
        if (frozenUntilStr != null) {
          frozenUntilNotifier.value = DateTime.tryParse(frozenUntilStr);
        }
        if (freezeReason != null) freezeReasonNotifier.value = freezeReason;
      }
    } catch (e) {
      debugPrint('MembershipService.fetchRemoteMembership notice: $e');
    }

    // 3. Fallback to auth user metadata if renewal date wasn't in payments or user_memberships
    final metadataRenewalStr = user.userMetadata?['renewal_date'] as String?;
    if (metadataRenewalStr != null) {
      final parsed = DateTime.tryParse(metadataRenewalStr);
      if (parsed != null) renewalDateNotifier.value = parsed;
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

    // Lock out race conditions from auth events
    _isUpdatingLocally = true;

    // Calculate new accurate renewal date based on billing period
    final newRenewalDate = customRenewalDate ?? calculateRenewalDate(cleanPeriod);

    // Optimistically update local state immediately
    currentTierNotifier.value = cleanTier;
    currentBillingPeriodNotifier.value = cleanPeriod;
    renewalDateNotifier.value = newRenewalDate;
    isFrozenNotifier.value = false;
    frozenUntilNotifier.value = null;
    freezeReasonNotifier.value = null;

    // Persist to local storage
    await _persistLocalState(
      tier: cleanTier,
      billingPeriod: cleanPeriod,
      renewalDate: newRenewalDate,
      isFrozen: false,
    );

    final user = _client.auth.currentUser;
    if (user != null) {
      final payload = {
        'user_id': user.id,
        'tier': cleanTier,
        'billing_period': cleanPeriod,
        'is_active': true,
        'renewal_date': newRenewalDate.toIso8601String(),
        'is_frozen': false,
        'frozen_until': null,
        'freeze_reason': null,
        'updated_at': DateTime.now().toIso8601String(),
      };

      // 1. Persist to Supabase Database Table `user_memberships`
      try {
        await _client.from('user_memberships').upsert(payload, onConflict: 'user_id');
      } catch (e) {
        debugPrint('user_memberships upsert failed, trying direct update: $e');
        try {
          await _client.from('user_memberships').update(payload).eq('user_id', user.id);
        } catch (_) {}
      }

      // 2. Persist to Auth User Metadata
      try {
        await _client.auth.updateUser(
          UserAttributes(data: {
            'membership_tier': cleanTier,
            'billing_period': cleanPeriod,
            'renewal_date': newRenewalDate.toIso8601String(),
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
    isFrozenNotifier.value = true;
    final until = DateTime.now().add(Duration(days: days));
    frozenUntilNotifier.value = until;
    freezeReasonNotifier.value = reason;

    // Push the renewal date forward by the frozen duration so no days are lost!
    renewalDateNotifier.value = renewalDateNotifier.value.add(Duration(days: days));

    await _persistLocalState(
      tier: currentTier,
      billingPeriod: currentBillingPeriod,
      renewalDate: renewalDateNotifier.value,
      isFrozen: true,
      frozenUntil: until,
      freezeReason: reason,
    );

    try {
      final user = _client.auth.currentUser;
      if (user != null) {
        final payload = {
          'is_frozen': true,
          'frozen_until': until.toIso8601String(),
          'freeze_reason': reason,
          'renewal_date': renewalDateNotifier.value.toIso8601String(),
        };

        // Persist to user metadata
        await _client.auth.updateUser(UserAttributes(data: payload));

        // Persist to user_memberships if exists
        try {
          await _client.from('user_memberships').update(payload).eq('user_id', user.id);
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
    isFrozenNotifier.value = false;
    frozenUntilNotifier.value = null;
    freezeReasonNotifier.value = null;

    await _persistLocalState(
      tier: currentTier,
      billingPeriod: currentBillingPeriod,
      renewalDate: renewalDateNotifier.value,
      isFrozen: false,
    );

    try {
      final user = _client.auth.currentUser;
      if (user != null) {
        final payload = {
          'is_frozen': false,
          'frozen_until': null,
          'freeze_reason': null,
        };

        // Persist to user metadata
        await _client.auth.updateUser(UserAttributes(data: payload));

        // Persist to user_memberships if exists
        try {
          await _client.from('user_memberships').update(payload).eq('user_id', user.id);
        } catch (_) {}
      }
      return true;
    } catch (e) {
      debugPrint('MembershipService.unfreezeMembership notice: $e');
      return true;
    }
  }
}
