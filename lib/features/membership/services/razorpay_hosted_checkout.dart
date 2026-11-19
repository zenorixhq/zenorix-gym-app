import 'dart:convert';
import 'package:fitnessapp/core/constants/razorpay_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class RazorpayPaymentLink {
  final String id;
  final String shortUrl;
  final String status;
  final int amount;

  const RazorpayPaymentLink({
    required this.id,
    required this.shortUrl,
    required this.status,
    required this.amount,
  });

  factory RazorpayPaymentLink.fromJson(Map<String, dynamic> json) {
    return RazorpayPaymentLink(
      id: json['id'] as String? ?? '',
      shortUrl: json['short_url'] as String? ?? '',
      status: json['status'] as String? ?? 'created',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
    );
  }
}

class RazorpayLinkStatus {
  final String status;
  final bool isPaid;
  final String? paymentId;
  final int? amountPaid;
  final String? paymentMethod;

  const RazorpayLinkStatus({
    required this.status,
    required this.isPaid,
    this.paymentId,
    this.amountPaid,
    this.paymentMethod,
  });

  factory RazorpayLinkStatus.fromJson(Map<String, dynamic> json) {
    final status = json['status'] as String? ?? 'created';
    final isPaid = status.toLowerCase() == 'paid';
    String? paymentId;
    int? amountPaid;
    String? paymentMethod;

    final payments = json['payments'] as List<dynamic>?;
    if (payments != null && payments.isNotEmpty) {
      final firstPayment = payments.first as Map<String, dynamic>;
      paymentId = firstPayment['payment_id'] as String?;
      amountPaid = (firstPayment['amount'] as num?)?.toInt();
      paymentMethod = firstPayment['method'] as String?;
    }

    return RazorpayLinkStatus(
      status: status,
      isPaid: isPaid,
      paymentId: paymentId ?? (isPaid ? json['id'] as String? : null),
      amountPaid: amountPaid,
      paymentMethod: paymentMethod,
    );
  }
}

class RazorpayHostedCheckoutService {
  static String get _basicAuthHeader {
    final credentials =
        '${RazorpayConstants.keyId}:${RazorpayConstants.keySecret}';
    return 'Basic ${base64Encode(utf8.encode(credentials))}';
  }

  static bool _hasRecurringDigits(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 5) return false;
    final firstChar = digits[digits.length - 1];
    return digits.split('').every((c) => c == firstChar);
  }

  /// Create a Razorpay standard hosted payment link
  static Future<RazorpayPaymentLink> createPaymentLink({
    required int amountInPaise,
    required String description,
    String? customerName,
    String? customerEmail,
    String? customerContact,
    Map<String, String>? notes,
  }) async {
    final uri = Uri.parse('https://api.razorpay.com/v1/payment_links');

    final name = customerName != null && customerName.trim().isNotEmpty
        ? customerName.trim()
        : 'Gym Member';
    final email = customerEmail != null && customerEmail.trim().isNotEmpty
        ? customerEmail.trim()
        : 'member@unit45gym.com';
    final contact = customerContact != null &&
            customerContact.trim().isNotEmpty &&
            !_hasRecurringDigits(customerContact.trim())
        ? customerContact.trim()
        : '+919876543210';

    final payload = {
      'amount': amountInPaise,
      'currency': RazorpayConstants.currency,
      'accept_partial': false,
      'description': description,
      'customer': {
        'name': name,
        'email': email,
        'contact': contact,
      },
      'notify': {
        'sms': false,
        'email': false,
      },
      'reminder_enable': false,
      'notes': notes ?? <String, String>{'app': 'Unit 45 Gym'},
    };

    debugPrint('[Razorpay] Creating hosted payment link for amount: $amountInPaise paise');

    final response = await http.post(
      uri,
      headers: {
        'Authorization': _basicAuthHeader,
        'Content-Type': 'application/json',
      },
      body: jsonEncode(payload),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      debugPrint(
          '[Razorpay] Payment link generated: id=${json['id']} url=${json['short_url']}');
      return RazorpayPaymentLink.fromJson(json);
    } else {
      debugPrint(
          '[Razorpay] Error creating link: ${response.statusCode} - ${response.body}');
      throw Exception(
          'Failed to create Razorpay payment link: ${response.statusCode} - ${response.body}');
    }
  }

  /// Check payment link status via Razorpay API
  static Future<RazorpayLinkStatus> checkPaymentLinkStatus(
      String linkId) async {
    final uri = Uri.parse('https://api.razorpay.com/v1/payment_links/$linkId');

    final response = await http.get(
      uri,
      headers: {
        'Authorization': _basicAuthHeader,
      },
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final status = RazorpayLinkStatus.fromJson(json);
      debugPrint(
          '[Razorpay] Checked link status for $linkId: status=${status.status}, isPaid=${status.isPaid}, paymentId=${status.paymentId}');
      return status;
    } else {
      debugPrint(
          '[Razorpay] Error checking link status: ${response.statusCode} - ${response.body}');
      throw Exception(
          'Failed to fetch payment link status: ${response.statusCode} - ${response.body}');
    }
  }

  /// Launch checkout short_url in user's browser or UPI app
  static Future<bool> launchCheckoutUrl(String shortUrl) async {
    final uri = Uri.parse(shortUrl);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        // Fallback to platform default
        return await launchUrl(uri);
      }
      return launched;
    } catch (e) {
      debugPrint('[Razorpay] Exception launching URL: $e');
      return await launchUrl(uri);
    }
  }
}
