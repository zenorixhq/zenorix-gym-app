import 'dart:async';
import 'package:fitnessapp/core/constants/razorpay_constants.dart';
import 'package:fitnessapp/features/admin/services/admin_service.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/membership/services/membership_service.dart';
import 'package:fitnessapp/features/membership/services/razorpay_gateway.dart';
import 'package:fitnessapp/features/membership/services/razorpay_hosted_checkout.dart';
import 'package:fitnessapp/features/profile/services/user_profile_service.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PaymentResult {
  final bool isSuccess;
  final bool isDismissed;
  final String? paymentId;
  final int? amountInRupees;
  final String? errorMessage;

  PaymentResult._({
    required this.isSuccess,
    this.isDismissed = false,
    this.paymentId,
    this.amountInRupees,
    this.errorMessage,
  });

  factory PaymentResult.success({
    required String paymentId,
    required int amountInRupees,
  }) {
    return PaymentResult._(
      isSuccess: true,
      paymentId: paymentId,
      amountInRupees: amountInRupees,
    );
  }

  factory PaymentResult.dismissed() {
    return PaymentResult._(
      isSuccess: false,
      isDismissed: true,
      errorMessage: 'Payment cancelled by user',
    );
  }

  factory PaymentResult.error(String message) {
    return PaymentResult._(
      isSuccess: false,
      errorMessage: message,
    );
  }
}

class HostedPaymentSession {
  final String linkId;
  final String shortUrl;
  final int amountInRupees;
  final String tier;
  final String billingPeriod;

  HostedPaymentSession({
    required this.linkId,
    required this.shortUrl,
    required this.amountInRupees,
    required this.tier,
    required this.billingPeriod,
  });
}

class PaymentService {
  static SupabaseClient? get _client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  /// Calculate price in rupees based on tier and period
  static int getPriceInRupees({
    required String tier,
    required String billingPeriod,
  }) {
    final cleanTier = tier.toLowerCase();
    final cleanPeriod = billingPeriod.toLowerCase();

    if (cleanTier == 'elite') {
      if (cleanPeriod == 'yearly') return 12590;
      if (cleanPeriod == 'quarterly') return 3820;
      return 1499; // monthly
    }

    if (cleanTier == 'pro') {
      if (cleanPeriod == 'yearly') return 8390;
      if (cleanPeriod == 'quarterly') return 2549;
      return 999; // monthly
    }

    // Basic
    if (cleanPeriod == 'yearly') return 4190;
    if (cleanPeriod == 'quarterly') return 1270;
    return 499; // monthly
  }

  /// Create a hosted payment link session with live UPI & cards support
  static Future<HostedPaymentSession> createHostedSession({
    required String targetTier,
    required String billingPeriod,
  }) async {
    final cleanTier = targetTier.toLowerCase();
    final cleanPeriod = billingPeriod.toLowerCase();
    final amountInRupees = getPriceInRupees(
      tier: cleanTier,
      billingPeriod: cleanPeriod,
    );
    final amountInPaise = amountInRupees * 100;

    final link = await RazorpayHostedCheckoutService.createPaymentLink(
      amountInPaise: amountInPaise,
      description:
          '${MembershipService.tierDisplayName(cleanTier)} ($cleanPeriod)',
      customerName: AuthService.displayName,
      customerEmail: AuthService.displayEmail,
      customerContact: '+919876543210',
      notes: {
        'tier': cleanTier,
        'billing_period': cleanPeriod,
        'merchant': RazorpayConstants.merchantName,
      },
    );

    // Launch checkout page immediately
    await RazorpayHostedCheckoutService.launchCheckoutUrl(link.shortUrl);

    return HostedPaymentSession(
      linkId: link.id,
      shortUrl: link.shortUrl,
      amountInRupees: amountInRupees,
      tier: cleanTier,
      billingPeriod: cleanPeriod,
    );
  }

  /// Verify status of a hosted payment session with Razorpay REST API
  static Future<PaymentResult> verifyHostedSession(
      HostedPaymentSession session) async {
    final status =
        await RazorpayHostedCheckoutService.checkPaymentLinkStatus(session.linkId);

    if (status.isPaid) {
      final user = _client?.auth.currentUser;
      final paymentId = status.paymentId ?? session.linkId;

      final previousTier = MembershipService.currentTier;

      // 1. Record payment in Supabase payments table
      await _recordPaymentLog(
        userId: user?.id,
        paymentId: paymentId,
        tier: session.tier,
        billingPeriod: session.billingPeriod,
        amount: session.amountInRupees,
      );

      // 2. Update user's active membership tier
      await MembershipService.upgradeMembership(
        tier: session.tier,
        billingPeriod: session.billingPeriod,
      );

      // 3. Automatically record to Admin Finances with timestamp & invoice
      await _notifyAdminFinances(
        tier: session.tier,
        billingPeriod: session.billingPeriod,
        amountInRupees: session.amountInRupees,
        paymentId: paymentId,
        isExtension: previousTier == session.tier.toLowerCase(),
      );

      return PaymentResult.success(
        paymentId: paymentId,
        amountInRupees: session.amountInRupees,
      );
    } else if (status.status == 'cancelled' || status.status == 'expired') {
      return PaymentResult.dismissed();
    } else {
      return PaymentResult.error(
          'Payment pending in Razorpay (status: ${status.status})');
    }
  }

  /// Launch Razorpay Checkout and record payment in Supabase upon success
  static Future<PaymentResult> startMembershipCheckout({
    required String targetTier,
    required String billingPeriod,
  }) async {
    final cleanTier = targetTier.toLowerCase();
    final cleanPeriod = billingPeriod.toLowerCase();

    // If downgrading/switching to basic, no payment is required
    if (cleanTier == 'basic') {
      await MembershipService.upgradeMembership(
        tier: 'basic',
        billingPeriod: cleanPeriod,
      );
      final profile = UserProfileService.profileNotifier.value;
      final memberName = profile.fullName.trim().isNotEmpty
          ? profile.fullName.trim()
          : (AuthService.displayName.trim().isNotEmpty
              ? AuthService.displayName.trim()
              : 'Anagh Sanil');
      await AdminService.syncMemberPlan(
        memberName: memberName,
        tier: 'basic',
        billingPeriod: cleanPeriod,
        renewalDate: MembershipService.renewalDateNotifier.value,
        gymBranch: profile.gymBranch,
      );
      return PaymentResult.success(
        paymentId: 'plan_switch_free',
        amountInRupees: 0,
      );
    }

    final amountInRupees = getPriceInRupees(
      tier: cleanTier,
      billingPeriod: cleanPeriod,
    );
    final amountInPaise = amountInRupees * 100;

    final user = _client?.auth.currentUser;
    final completer = Completer<PaymentResult>();

    final options = {
      'key': RazorpayConstants.keyId,
      'amount': amountInPaise,
      'currency': RazorpayConstants.currency,
      'name': RazorpayConstants.merchantName,
      'description':
          '${MembershipService.tierDisplayName(cleanTier)} ($cleanPeriod)',
      'name_prefill': AuthService.displayName,
      'email_prefill': AuthService.displayEmail,
      'contact_prefill': '+919876543210',
      'theme_color': RazorpayConstants.themeColor,
    };

    RazorpayWebGateway.openCheckout(
      options: options,
      onSuccess: (paymentId) async {
        debugPrint('Razorpay payment verified: $paymentId');

        final previousTier = MembershipService.currentTier;

        // 1. Record payment in Supabase payments table
        await _recordPaymentLog(
          userId: user?.id,
          paymentId: paymentId,
          tier: cleanTier,
          billingPeriod: cleanPeriod,
          amount: amountInRupees,
        );

        // 2. Update user's active membership tier
        await MembershipService.upgradeMembership(
          tier: cleanTier,
          billingPeriod: cleanPeriod,
        );

        // 3. Automatically record to Admin Finances with timestamp & invoice
        await _notifyAdminFinances(
          tier: cleanTier,
          billingPeriod: cleanPeriod,
          amountInRupees: amountInRupees,
          paymentId: paymentId,
          isExtension: previousTier == cleanTier,
        );

        if (!completer.isCompleted) {
          completer.complete(
            PaymentResult.success(
              paymentId: paymentId,
              amountInRupees: amountInRupees,
            ),
          );
        }
      },
      onDismiss: () {
        debugPrint('Razorpay checkout dismissed');
        if (!completer.isCompleted) {
          completer.complete(PaymentResult.dismissed());
        }
      },
      onError: (error) {
        debugPrint('Razorpay error: $error');
        if (!completer.isCompleted) {
          completer.complete(PaymentResult.error(error));
        }
      },
    );

    return completer.future;
  }

  /// Instant test verification for simulation & review without external popup dependencies
  static Future<PaymentResult> completeTestCheckout({
    required String targetTier,
    required String billingPeriod,
  }) async {
    final cleanTier = targetTier.toLowerCase();
    final cleanPeriod = billingPeriod.toLowerCase();
    final user = _client?.auth.currentUser;

    if (cleanTier == 'basic') {
      await MembershipService.upgradeMembership(
        tier: 'basic',
        billingPeriod: cleanPeriod,
      );
      final profile = UserProfileService.profileNotifier.value;
      final memberName = profile.fullName.trim().isNotEmpty
          ? profile.fullName.trim()
          : (AuthService.displayName.trim().isNotEmpty
              ? AuthService.displayName.trim()
              : 'Anagh Sanil');
      await AdminService.syncMemberPlan(
        memberName: memberName,
        tier: 'basic',
        billingPeriod: cleanPeriod,
        renewalDate: MembershipService.renewalDateNotifier.value,
        gymBranch: profile.gymBranch,
      );
      return PaymentResult.success(
        paymentId: 'plan_switch_free',
        amountInRupees: 0,
      );
    }

    final amountInRupees = getPriceInRupees(
      tier: cleanTier,
      billingPeriod: cleanPeriod,
    );

    final paymentId = 'pay_test_${DateTime.now().millisecondsSinceEpoch}';

    final previousTier = MembershipService.currentTier;

    // 1. Record payment in Supabase payments table
    await _recordPaymentLog(
      userId: user?.id,
      paymentId: paymentId,
      tier: cleanTier,
      billingPeriod: cleanPeriod,
      amount: amountInRupees,
    );

    // 2. Update user's active membership tier
    await MembershipService.upgradeMembership(
      tier: cleanTier,
      billingPeriod: cleanPeriod,
    );

    // 3. Automatically record to Admin Finances with timestamp & invoice
    await _notifyAdminFinances(
      tier: cleanTier,
      billingPeriod: cleanPeriod,
      amountInRupees: amountInRupees,
      paymentId: paymentId,
      isExtension: previousTier == cleanTier,
    );

    return PaymentResult.success(
      paymentId: paymentId,
      amountInRupees: amountInRupees,
    );
  }

  /// Dispatches the confirmed payment to AdminService finances and member records
  static Future<void> _notifyAdminFinances({
    required String tier,
    required String billingPeriod,
    required int amountInRupees,
    required String paymentId,
    required bool isExtension,
  }) async {
    try {
      final profile = UserProfileService.profileNotifier.value;
      final memberName = profile.fullName.trim().isNotEmpty
          ? profile.fullName.trim()
          : (AuthService.displayName.trim().isNotEmpty
              ? AuthService.displayName.trim()
              : 'Anagh Sanil');

      await AdminService.recordMembershipPayment(
        memberName: memberName,
        tier: tier,
        billingPeriod: billingPeriod,
        amount: amountInRupees,
        paymentId: paymentId,
        isExtension: isExtension,
        renewalDate: MembershipService.renewalDateNotifier.value,
        gymBranch: profile.gymBranch,
      );
    } catch (e) {
      debugPrint('PaymentService._notifyAdminFinances notice: $e');
    }
  }

  /// Store payment log in Supabase `payments` table
  static Future<void> _recordPaymentLog({
    String? userId,
    required String paymentId,
    required String tier,
    required String billingPeriod,
    required int amount,
  }) async {
    if (userId == null || _client == null) return;

    try {
      await _client!.from('payments').insert({
        'user_id': userId,
        'payment_id': paymentId,
        'tier': tier,
        'billing_period': billingPeriod,
        'amount': amount,
        'currency': RazorpayConstants.currency,
        'status': 'success',
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Notice: could not record payment in payments table: $e');
    }
  }
}
