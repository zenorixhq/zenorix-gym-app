class RazorpayWebGateway {
  static void openCheckout({
    required Map<String, dynamic> options,
    required void Function(String paymentId) onSuccess,
    required void Function() onDismiss,
    required void Function(String error) onError,
  }) {
    // Non-web fallback simulation
    onSuccess('pay_simulated_${DateTime.now().millisecondsSinceEpoch}');
  }
}
