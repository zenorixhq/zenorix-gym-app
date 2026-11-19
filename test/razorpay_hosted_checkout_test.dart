import 'package:fitnessapp/features/membership/services/razorpay_hosted_checkout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RazorpayHostedCheckoutService Tests', () {
    test('RazorpayPaymentLink parses JSON accurately', () {
      final json = {
        'id': 'plink_test123',
        'short_url': 'https://rzp.io/rzp/test123',
        'status': 'created',
        'amount': 99900,
      };

      final link = RazorpayPaymentLink.fromJson(json);
      expect(link.id, 'plink_test123');
      expect(link.shortUrl, 'https://rzp.io/rzp/test123');
      expect(link.status, 'created');
      expect(link.amount, 99900);
    });

    test('RazorpayLinkStatus parses paid status with payment details', () {
      final json = {
        'id': 'plink_test123',
        'status': 'paid',
        'payments': [
          {
            'payment_id': 'pay_live_456',
            'amount': 99900,
            'method': 'upi',
          }
        ]
      };

      final status = RazorpayLinkStatus.fromJson(json);
      expect(status.status, 'paid');
      expect(status.isPaid, isTrue);
      expect(status.paymentId, 'pay_live_456');
      expect(status.amountPaid, 99900);
      expect(status.paymentMethod, 'upi');
    });

    test('RazorpayLinkStatus parses unpaid status accurately', () {
      final json = {
        'id': 'plink_test123',
        'status': 'created',
        'payments': <dynamic>[]
      };

      final status = RazorpayLinkStatus.fromJson(json);
      expect(status.status, 'created');
      expect(status.isPaid, isFalse);
      expect(status.paymentId, isNull);
    });

    test('Live Razorpay API test: creates payment link and verifies status',
        () async {
      final link = await RazorpayHostedCheckoutService.createPaymentLink(
        amountInPaise: 99900,
        description: 'Unit 45 Gym Test Pro Subscription',
        customerName: 'Test Member',
        customerEmail: 'test@unit45gym.com',
        customerContact: '+919876543210',
      );

      expect(link.id, startsWith('plink_'));
      expect(link.shortUrl, startsWith('https://rzp.io/'));
      expect(link.amount, 99900);

      // Verify status check
      final status =
          await RazorpayHostedCheckoutService.checkPaymentLinkStatus(link.id);
      expect(status.status, 'created');
      expect(status.isPaid, isFalse);
    });
  });
}
