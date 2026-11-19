import 'dart:async';
import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/features/badges/services/achievement_notification_service.dart';
import 'package:fitnessapp/features/membership/services/membership_service.dart';
import 'package:fitnessapp/features/membership/services/payment_service.dart';
import 'package:fitnessapp/features/membership/services/razorpay_hosted_checkout.dart';
import 'package:fitnessapp/shared/widgets/action_success_toast.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MembershipCheckoutModal extends StatefulWidget {
  final String targetTier;
  final String initialPeriod;

  const MembershipCheckoutModal({
    super.key,
    required this.targetTier,
    this.initialPeriod = 'yearly',
  });

  /// Static helper to display the modal bottom sheet
  static Future<void> show(
    BuildContext context, {
    required String targetTier,
    String initialPeriod = 'yearly',
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MembershipCheckoutModal(
        targetTier: targetTier,
        initialPeriod: initialPeriod,
      ),
    );
  }

  @override
  State<MembershipCheckoutModal> createState() =>
      _MembershipCheckoutModalState();
}

class _MembershipCheckoutModalState extends State<MembershipCheckoutModal> {
  late String _selectedTier;
  late String _selectedPeriod;
  bool _isProcessing = false;
  String? _statusMessage;

  HostedPaymentSession? _activeSession;
  Timer? _autoVerifyTimer;
  bool _isVerifying = false;

  @override
  void initState() {
    super.initState();
    _selectedTier = widget.targetTier.toLowerCase();
    _selectedPeriod = widget.initialPeriod.toLowerCase();
  }

  @override
  void dispose() {
    _autoVerifyTimer?.cancel();
    super.dispose();
  }

  int get _priceInRupees {
    return PaymentService.getPriceInRupees(
      tier: _selectedTier,
      billingPeriod: _selectedPeriod,
    );
  }

  String get _periodLabel {
    if (_selectedPeriod == 'yearly') return 'year';
    if (_selectedPeriod == 'quarterly') return 'quarter';
    return 'month';
  }

  List<String> get _perks {
    if (_selectedTier == 'elite') {
      return const [
        '1-on-1 Dedicated Personal Trainer',
        'VIP Gym & Spa Locker Access',
        'Custom Macro & Nutritionist Plan',
        'Advanced InBody Composition Analytics',
        'Smart Watch & Health Connect Integration',
        'Priority 24/7 VIP Concierge Support',
      ];
    }
    if (_selectedTier == 'pro') {
      return const [
        'Unlimited Gym Access All Days',
        'Advanced InBody Composition Tracking',
        'AI Fitness Guidance & Recovery Planner',
        'Smart Watch & Wearables Integration',
        'Custom Workout Builder',
      ];
    }
    return const [
      'Standard Workout Plans & History',
      'Daily Nutrition & Calorie Tracking',
      'Basic Body Weight & Measurements',
    ];
  }

  Future<void> _handleRazorpayCheckout() async {
    if (_isProcessing) return;
    setState(() {
      _isProcessing = true;
      _statusMessage = 'Creating secure Razorpay session...';
    });

    try {
      final session = await PaymentService.createHostedSession(
        targetTier: _selectedTier,
        billingPeriod: _selectedPeriod,
      );

      if (!mounted) return;

      setState(() {
        _isProcessing = false;
        _statusMessage = null;
        _activeSession = session;
      });

      _startAutoVerification(session);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _statusMessage = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open checkout: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _startAutoVerification(HostedPaymentSession session) {
    _autoVerifyTimer?.cancel();
    int pollCount = 0;
    const maxPolls = 100; // 5 minutes

    _autoVerifyTimer =
        Timer.periodic(const Duration(seconds: 3), (timer) async {
      pollCount++;
      if (pollCount > maxPolls || !mounted || _activeSession == null) {
        timer.cancel();
        return;
      }

      if (_isVerifying) return;
      _isVerifying = true;

      try {
        final result = await PaymentService.verifyHostedSession(session);
        if (!mounted) return;

        if (result.isSuccess) {
          timer.cancel();
          setState(() {
            _activeSession = null;
            _isVerifying = false;
          });
          _handlePaymentResult(result);
        } else if (result.isDismissed) {
          timer.cancel();
          setState(() {
            _activeSession = null;
            _isVerifying = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Payment session cancelled or expired.'),
            ),
          );
        }
      } catch (e) {
        debugPrint('[Razorpay Checkout Modal] Auto-verify poll check error: $e');
      } finally {
        if (mounted) {
          setState(() {
            _isVerifying = false;
          });
        }
      }
    });
  }

  Future<void> _handleManualVerify() async {
    if (_activeSession == null || _isVerifying) return;
    setState(() {
      _isVerifying = true;
    });

    try {
      final result = await PaymentService.verifyHostedSession(_activeSession!);
      if (!mounted) return;

      if (result.isSuccess) {
        _autoVerifyTimer?.cancel();
        setState(() {
          _activeSession = null;
          _isVerifying = false;
        });
        _handlePaymentResult(result);
      } else {
        setState(() {
          _isVerifying = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result.errorMessage ??
                  'Payment not completed yet in Razorpay. Please finish the payment and tap Verify.',
            ),
            backgroundColor: const Color(0xFFF59E0B),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isVerifying = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error checking payment: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _handleCancelSession() {
    _autoVerifyTimer?.cancel();
    setState(() {
      _activeSession = null;
      _isVerifying = false;
    });
  }

  Future<void> _handleTestCheckout() async {
    if (_isProcessing) return;
    setState(() {
      _isProcessing = true;
      _statusMessage = 'Verifying instant test payment...';
    });

    final result = await PaymentService.completeTestCheckout(
      targetTier: _selectedTier,
      billingPeriod: _selectedPeriod,
    );

    if (!mounted) return;

    setState(() {
      _isProcessing = false;
      _statusMessage = null;
    });

    _handlePaymentResult(result);
  }

  Future<void> _handlePaymentResult(PaymentResult result) async {
    if (result.isSuccess) {
      Navigator.of(context).pop();

      final tierTitle = MembershipService.tierDisplayName(_selectedTier);
      final paymentMsg = result.amountInRupees != null &&
              result.amountInRupees! > 0
          ? 'Payment of ₹${result.amountInRupees} verified (ID: ${result.paymentId}). You are now an active $tierTitle!'
          : 'You are now an active $tierTitle.';

      if (_selectedTier == 'elite') {
        await AchievementNotificationService.notifyEliteTier(context);
      } else {
        await ActionSuccessToast.show(
          context: context,
          imageAsset: 'assets/images/proIcon.png',
          title: _selectedTier == 'basic'
              ? 'Plan Updated!'
              : 'Payment Successful!',
          message: paymentMsg,
          badgeText:
              _selectedTier == 'basic' ? 'PLAN SWITCH' : 'VERIFIED • ACTIVE',
          buttonText: 'Awesome!',
        );
      }
    } else if (result.isDismissed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment checkout cancelled.'),
          duration: Duration(seconds: 2),
        ),
      );
    } else if (result.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment error: ${result.errorMessage}'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isElite = _selectedTier == 'elite';
    final isPro = _selectedTier == 'pro';
    final isBasic = _selectedTier == 'basic';

    final gradientColors = isElite
        ? const [Color(0xFF3B0764), Color(0xFF6B21A8), Color(0xFF9333EA)]
        : (isPro
            ? const [Color(0xFF6000F0), Color(0xFF973DFA)]
            : const [Color(0xFF1E293B), Color(0xFF334155)]);

    final tierBadgeTitle = isElite
        ? 'VIP ALL-ACCESS'
        : (isPro ? 'MOST POPULAR' : 'STANDARD');

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppRadii.xxl),
          topRight: Radius.circular(AppRadii.xxl),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top drag bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(AppRadii.full),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Title Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _activeSession != null
                        ? 'Checkout Active'
                        : 'Membership Subscription',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'ClashDisplay',
                      color: AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      _autoVerifyTimer?.cancel();
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.close_rounded,
                        color: AppColors.textMuted),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // If an active hosted session is in progress, show Active Session Card
              if (_activeSession != null) ...[
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(AppRadii.xl),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEDE9FE),
                              borderRadius:
                                  BorderRadius.circular(AppRadii.full),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.lock_rounded,
                                    size: 12, color: Color(0xFF7C3AED)),
                                SizedBox(width: 4),
                                Text(
                                  'RAZORPAY SECURE CHECKOUT',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF7C3AED),
                                    fontFamily: 'ClashDisplay',
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius:
                                  BorderRadius.circular(AppRadii.full),
                            ),
                            child: const Text(
                              'LIVE SESSION',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF92400E),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        '₹${_activeSession!.amountInRupees}',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'ClashDisplay',
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Upgrading to ${MembershipService.tierDisplayName(_activeSession!.tier)} (${_activeSession!.billingPeriod})',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEDE9FE).withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(AppRadii.md),
                          border: Border.all(color: const Color(0xFFDDD6FE)),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Complete your payment:',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF5B21B6),
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              '1. Choose UPI (GPay, PhonePe, Paytm, CRED) or Card in the payment page.',
                              style: TextStyle(
                                  fontSize: 12, color: Color(0xFF334155)),
                            ),
                            SizedBox(height: 4),
                            Text(
                              '2. Authorize payment in your UPI or banking app.',
                              style: TextStyle(
                                  fontSize: 12, color: Color(0xFF334155)),
                            ),
                            SizedBox(height: 4),
                            Text(
                              '3. Return here and tap "Verify Payment" (or wait for auto-detection).',
                              style: TextStyle(
                                  fontSize: 12, color: Color(0xFF334155)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            width: 13,
                            height: 13,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFF7C3AED),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _isVerifying
                                ? 'Checking payment with Razorpay...'
                                : 'Listening for payment confirmation...',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF7C3AED),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ProActionButton(
                        text: 'I Have Paid • Verify Payment',
                        isLoading: _isVerifying,
                        onTap: _handleManualVerify,
                        fontSize: 15,
                        radius: AppRadii.lg,
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () =>
                            RazorpayHostedCheckoutService.launchCheckoutUrl(
                                _activeSession!.shortUrl),
                        icon: const Icon(Icons.open_in_new_rounded,
                            size: 16, color: Color(0xFF64748B)),
                        label: const Text(
                          'Re-open Payment Page',
                          style: TextStyle(
                            color: Color(0xFF334155),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'ClashDisplay',
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadii.lg),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: TextButton(
                          onPressed: _handleCancelSession,
                          child: const Text(
                            'Cancel Payment Session',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // Hero Plan Banner
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: gradientColors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(AppRadii.xl),
                    boxShadow: [
                      BoxShadow(
                        color: gradientColors.first.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius:
                                  BorderRadius.circular(AppRadii.full),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.4),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              tierBadgeTitle,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'ClashDisplay',
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          if (_selectedPeriod == 'yearly')
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFBBF24),
                                borderRadius:
                                    BorderRadius.circular(AppRadii.full),
                              ),
                              child: const Text(
                                'SAVE 30%',
                                style: TextStyle(
                                  color: Color(0xFF78350F),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  fontFamily: 'ClashDisplay',
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        MembershipService.tierDisplayName(_selectedTier),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'ClashDisplay',
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '₹$_priceInRupees',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'ClashDisplay',
                            ),
                          ),
                          Text(
                            ' / $_periodLabel',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Billing Period Selector Tabs
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _PeriodTab(
                          title: 'Monthly',
                          subtitle: 'Flexible',
                          isSelected: _selectedPeriod == 'monthly',
                          onTap: () =>
                              setState(() => _selectedPeriod = 'monthly'),
                        ),
                      ),
                      Expanded(
                        child: _PeriodTab(
                          title: 'Quarterly',
                          subtitle: '15% Off',
                          isSelected: _selectedPeriod == 'quarterly',
                          onTap: () =>
                              setState(() => _selectedPeriod = 'quarterly'),
                        ),
                      ),
                      Expanded(
                        child: _PeriodTab(
                          title: 'Yearly',
                          subtitle: '30% Off',
                          badge: 'Best Value',
                          isSelected: _selectedPeriod == 'yearly',
                          onTap: () =>
                              setState(() => _selectedPeriod = 'yearly'),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Included Features Checklist
                const Text(
                  'WHAT IS INCLUDED',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 10),

                ..._perks.map((perk) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 2),
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                              color: Color(0xFFEDE9FE),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 13,
                              color: Color(0xFF7C3AED),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              perk,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),

                const SizedBox(height: 16),

                if (_statusMessage != null) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF7C3AED),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _statusMessage!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF7C3AED),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Primary Action: Pay via Razorpay
                if (!isBasic) ...[
                  ProActionButton(
                    text: 'Pay ₹$_priceInRupees with Razorpay',
                    isLoading: _isProcessing,
                    onTap: _handleRazorpayCheckout,
                    fontSize: 15,
                    radius: AppRadii.lg,
                  ),
                  const SizedBox(height: 10),

                  // Instant Test Payment Fallback (1-click verify)
                  OutlinedButton.icon(
                    onPressed: _isProcessing ? null : _handleTestCheckout,
                    icon: const Icon(Icons.bolt_rounded,
                        size: 16, color: Color(0xFF7C3AED)),
                    label: const Text(
                      'Instant Test Checkout (1-Click Demo)',
                      style: TextStyle(
                        color: Color(0xFF7C3AED),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'ClashDisplay',
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                          color: Color(0xFFDDD6FE), width: 1.2),
                      backgroundColor: const Color(0xFFF5F3FF),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.lg),
                      ),
                    ),
                  ),
                ] else ...[
                  ProActionButton(
                    text: 'Switch to Free Basic Plan',
                    isLoading: _isProcessing,
                    onTap: _handleTestCheckout,
                    fontSize: 15,
                    radius: AppRadii.lg,
                  ),
                ],

                const SizedBox(height: 10),
                Center(
                  child: TextButton(
                    onPressed: () {
                      _autoVerifyTimer?.cancel();
                      Navigator.of(context).pop();
                      context.push(AppRoutes.membership);
                    },
                    child: const Text(
                      'Explore All Membership Plans & Perks →',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF7C3AED),
                        fontFamily: 'ClashDisplay',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PeriodTab extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? badge;
  final bool isSelected;
  final VoidCallback onTap;

  const _PeriodTab({
    required this.title,
    required this.subtitle,
    this.badge,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadii.md),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            if (badge != null && isSelected)
              Container(
                margin: const EdgeInsets.only(bottom: 2),
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDE68A),
                  borderRadius: BorderRadius.circular(AppRadii.full),
                ),
                child: Text(
                  badge!,
                  style: const TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF92400E),
                  ),
                ),
              ),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? const Color(0xFF0F172A)
                    : const Color(0xFF64748B),
                fontFamily: 'ClashDisplay',
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? const Color(0xFF7C3AED)
                    : const Color(0xFF94A3B8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
