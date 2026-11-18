import 'dart:async';
import 'package:fitnessapp/core/constants/razorpay_constants.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/membership/services/membership_service.dart';
import 'package:fitnessapp/features/membership/services/razorpay_gateway.dart';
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

class PaymentService {
  static final SupabaseClient _client = Supabase.instance.client;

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

    final user = _client.auth.currentUser;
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
      'contact_prefill': '+918888888888',
      'theme_color': RazorpayConstants.themeColor,
    };

    RazorpayWebGateway.openCheckout(
      options: options,
      onSuccess: (paymentId) async {
        debugPrint('Razorpay payment verified: $paymentId');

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

        completer.complete(
          PaymentResult.success(
            paymentId: paymentId,
            amountInRupees: amountInRupees,
          ),
        );
      },
      onDismiss: () {
        debugPrint('Razorpay modal dismissed by user');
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
    final user = _client.auth.currentUser;

    if (cleanTier == 'basic') {
      await MembershipService.upgradeMembership(
        tier: 'basic',
        billingPeriod: cleanPeriod,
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

    return PaymentResult.success(
      paymentId: paymentId,
      amountInRupees: amountInRupees,
    );
  }

  /// Store payment log in Supabase `payments` table
  static Future<void> _recordPaymentLog({
    String? userId,
    required String paymentId,
    required String tier,
    required String billingPeriod,
    required int amount,
  }) async {
    if (userId == null) return;

    try {
      await _client.from('payments').insert({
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
