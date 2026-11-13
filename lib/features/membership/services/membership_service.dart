import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MembershipService {
  static final SupabaseClient _client = Supabase.instance.client;

  /// Reactive notifier holding the user's active tier ('basic', 'pro', 'elite')
  static final ValueNotifier<String> currentTierNotifier =
      ValueNotifier<String>('basic');

  /// Reactive notifier holding active billing period ('monthly', 'quarterly', 'yearly')
  static final ValueNotifier<String> currentBillingPeriodNotifier =
      ValueNotifier<String>('monthly');

  static String get currentTier => currentTierNotifier.value;
  static String get currentBillingPeriod => currentBillingPeriodNotifier.value;

  static bool get isBasic => currentTier == 'basic';
  static bool get isPro => currentTier == 'pro';
  static bool get isElite => currentTier == 'elite';
  static bool get isProOrElite => currentTier == 'pro' || currentTier == 'elite';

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

  /// Initialize and load membership from Supabase
  static Future<void> initialize() async {
    _loadFromLocalSession();

    // Listen to auth changes so membership stays in sync on login/logout
    _client.auth.onAuthStateChange.listen((data) {
      if (data.session != null) {
        _loadFromLocalSession();
        fetchRemoteMembership();
      } else {
        currentTierNotifier.value = 'basic';
        currentBillingPeriodNotifier.value = 'monthly';
      }
    });

    await fetchRemoteMembership();
  }

  /// Quick load from local user metadata
  static void _loadFromLocalSession() {
    final user = _client.auth.currentUser;
    if (user != null) {
      final metadataTier = user.userMetadata?['membership_tier'] as String?;
      if (metadataTier != null && metadataTier.isNotEmpty) {
        currentTierNotifier.value = metadataTier.toLowerCase();
      }
      final metadataPeriod = user.userMetadata?['billing_period'] as String?;
      if (metadataPeriod != null && metadataPeriod.isNotEmpty) {
        currentBillingPeriodNotifier.value = metadataPeriod.toLowerCase();
      }
    }
  }

  /// Fetch latest membership from Supabase `user_memberships` table
  static Future<void> fetchRemoteMembership() async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    try {
      final data = await _client
          .from('user_memberships')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();

      if (data != null) {
        final tier = data['tier'] as String?;
        final period = data['billing_period'] as String?;
        if (tier != null && tier.isNotEmpty) {
          currentTierNotifier.value = tier.toLowerCase();
        }
        if (period != null && period.isNotEmpty) {
          currentBillingPeriodNotifier.value = period.toLowerCase();
        }
      }
    } catch (e) {
      debugPrint('MembershipService.fetchRemoteMembership notice: $e');
    }
  }

  /// Upgrade or change membership plan
  static Future<bool> upgradeMembership({
    required String tier,
    required String billingPeriod,
  }) async {
    final cleanTier = tier.toLowerCase();
    final cleanPeriod = billingPeriod.toLowerCase();

    // Optimistically update local state immediately
    currentTierNotifier.value = cleanTier;
    currentBillingPeriodNotifier.value = cleanPeriod;

    final user = _client.auth.currentUser;
    if (user == null) return true;

    // 1. Persist to Auth User Metadata
    try {
      await _client.auth.updateUser(
        UserAttributes(data: {
          'membership_tier': cleanTier,
          'billing_period': cleanPeriod,
        }),
      );
    } catch (e) {
      debugPrint('Failed to update auth metadata: $e');
    }

    // 2. Persist to Supabase Database Table `user_memberships`
    try {
      await _client.from('user_memberships').upsert({
        'user_id': user.id,
        'tier': cleanTier,
        'billing_period': cleanPeriod,
        'is_active': true,
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'user_id');
      return true;
    } catch (e) {
      debugPrint('Failed to upsert user_memberships: $e');
      // Even if table doesn't exist yet, metadata is saved
      return true;
    }
  }
}
