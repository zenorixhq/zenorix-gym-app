import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class RazorpayWebGateway {
  static Razorpay? _razorpay;

  static void openCheckout({
    required Map<String, dynamic> options,
    required void Function(String paymentId) onSuccess,
    required void Function() onDismiss,
    required void Function(String error) onError,
  }) {
    // Fallback simulation for Desktop (Windows/macOS/Linux) where Razorpay native SDK is not supported
    if (!kIsWeb && !Platform.isAndroid && !Platform.isIOS) {
      debugPrint('[Razorpay] Desktop platform detected, using simulation');
      onSuccess('pay_desktop_${DateTime.now().millisecondsSinceEpoch}');
      return;
    }

    try {
      _razorpay?.clear();
      _razorpay = Razorpay();

      _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS,
          (PaymentSuccessResponse response) {
        debugPrint('[Razorpay] Native payment success: ${response.paymentId}');
        final pid = response.paymentId ??
            'pay_${DateTime.now().millisecondsSinceEpoch}';
        onSuccess(pid);
        _razorpay?.clear();
      });

      _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR,
          (PaymentFailureResponse response) {
        debugPrint(
            '[Razorpay] Native payment error: ${response.code} - ${response.message}');
        if (response.code == Razorpay.PAYMENT_CANCELLED) {
          onDismiss();
        } else {
          onError(response.message ?? 'Payment failed');
        }
        _razorpay?.clear();
      });

      _razorpay!.on(Razorpay.EVENT_EXTERNAL_WALLET,
          (ExternalWalletResponse response) {
        debugPrint(
            '[Razorpay] Native external wallet chosen: ${response.walletName}');
        final walletId =
            'wallet_${response.walletName ?? 'external'}_${DateTime.now().millisecondsSinceEpoch}';
        onSuccess(walletId);
        _razorpay?.clear();
      });

      // Prepare official Razorpay options format
      final rzpOptions = <String, dynamic>{
        'key': options['key'],
        'amount': options['amount'],
        'name': options['name'] ?? 'Unit 45 Gym',
        'description': options['description'] ?? 'Membership Subscription',
        'currency': options['currency'] ?? 'INR',
        'prefill': {
          'name': options['name_prefill'] ?? '',
          'email': options['email_prefill'] ?? '',
          'contact': options['contact_prefill'] ?? '',
        },
        'theme': {
          'color': options['theme_color'] ?? '#7C3AED',
        },
      };

      _razorpay!.open(rzpOptions);
    } catch (e) {
      debugPrint('[Razorpay] Exception opening checkout: $e');
      onError(e.toString());
    }
  }
}
