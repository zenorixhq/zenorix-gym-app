import 'dart:async';
import 'package:fitnessapp/features/membership/services/razorpay_hosted_checkout.dart';
import 'package:flutter/foundation.dart';

class RazorpayWebGateway {
  static Timer? _pollingTimer;

  static void openCheckout({
    required Map<String, dynamic> options,
    required void Function(String paymentId) onSuccess,
    required void Function() onDismiss,
    required void Function(String error) onError,
  }) async {
    _pollingTimer?.cancel();

    try {
      final amount = (options['amount'] as num?)?.toInt() ?? 10000;
      final description =
          options['description'] as String? ?? 'Membership Subscription';
      final customerName = options['name_prefill'] as String?;
      final customerEmail = options['email_prefill'] as String?;
      final customerContact = options['contact_prefill'] as String?;

      debugPrint(
          '[Razorpay Mobile] Initiating hosted checkout link for ₹${amount / 100}...');

      // 1. Create standard Razorpay payment link
      final link = await RazorpayHostedCheckoutService.createPaymentLink(
        amountInPaise: amount,
        description: description,
        customerName: customerName,
        customerEmail: customerEmail,
        customerContact: customerContact,
        notes: {
          'app': 'Unit 45 Gym',
          'currency': options['currency'] ?? 'INR',
        },
      );

      // 2. Launch external browser / UPI sheet
      final launched =
          await RazorpayHostedCheckoutService.launchCheckoutUrl(link.shortUrl);
      if (!launched) {
        onError('Could not launch payment browser');
        return;
      }

      // 3. Poll payment status every 3 seconds (up to 5 minutes / 100 polls)
      int pollCount = 0;
      const maxPolls = 100;

      _pollingTimer =
          Timer.periodic(const Duration(seconds: 3), (timer) async {
        pollCount++;
        if (pollCount > maxPolls) {
          timer.cancel();
          debugPrint('[Razorpay Mobile] Polling timed out after 5 minutes');
          onError('Payment verification timed out. If amount was debited, please contact support.');
          return;
        }

        try {
          final status =
              await RazorpayHostedCheckoutService.checkPaymentLinkStatus(
                  link.id);

          if (status.isPaid) {
            timer.cancel();
            debugPrint(
                '[Razorpay Mobile] Payment verified! ID: ${status.paymentId}');
            onSuccess(status.paymentId ?? link.id);
          } else if (status.status == 'cancelled' ||
              status.status == 'expired') {
            timer.cancel();
            debugPrint(
                '[Razorpay Mobile] Payment link status: ${status.status}');
            onDismiss();
          }
        } catch (e) {
          debugPrint('[Razorpay Mobile] Status poll check error: $e');
        }
      });
    } catch (e) {
      debugPrint('[Razorpay Mobile] Failed to start checkout: $e');
      onError(e.toString());
    }
  }

  static void cancelActiveSession() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }
}
