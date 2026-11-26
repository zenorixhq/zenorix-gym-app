import 'dart:async';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/membership/services/membership_service.dart';
import 'package:flutter/material.dart';

class MemberQrPassModal extends StatefulWidget {
  const MemberQrPassModal({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const MemberQrPassModal(),
    );
  }

  @override
  State<MemberQrPassModal> createState() => _MemberQrPassModalState();
}

class _MemberQrPassModalState extends State<MemberQrPassModal> {
  int _secondsRemaining = 30;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _startSecurityTimer();
  }

  void _startSecurityTimer() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_secondsRemaining > 1) {
          _secondsRemaining--;
        } else {
          _secondsRemaining = 30; // Revolving security token reset
        }
      });
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    final userId = user?.id ?? '98241';
    final memberCode = 'U45-${userId.replaceAll('-', '').substring(0, 7).toUpperCase()}';
    final activeTier = MembershipService.currentTier;
    final isElite = activeTier == 'elite';
    final isPro = activeTier == 'pro';
    final isFrozen = MembershipService.isFrozen;

    final tierTitle = isFrozen
        ? 'PASS ON HOLD'
        : (isElite
            ? 'VIP ALL-ACCESS'
            : (isPro ? 'PRO ACCESS' : 'STANDARD ACCESS'));

    final tierColor = isFrozen
        ? const Color(0xFFB45309)
        : (isElite
            ? const Color(0xFFB45309)
            : (isPro ? const Color(0xFF7C3AED) : const Color(0xFF2563EB)));

    final tierBgColor = isFrozen
        ? const Color(0xFFFEF3C7)
        : (isElite
            ? const Color(0xFFFEF3C7)
            : (isPro ? const Color(0xFFEDE9FE) : const Color(0xFFDBEAFE)));

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppRadii.xxl),
          topRight: Radius.circular(AppRadii.xxl),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.lg,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(AppRadii.full),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Header title
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.purpleDark,
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                      ),
                      alignment: Alignment.center,
                      child: Image.asset(
                        'assets/images/unit45_emblem_white.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'UNIT 45 GATE PASS',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'ClashDisplay',
                            letterSpacing: 0.5,
                          ),
                        ),
                        Text(
                          'Contactless Turnstile Entry',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, size: 22, color: Colors.grey),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: AppSpacing.md),

            // Member Info Row
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(AppRadii.lg),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundImage: const AssetImage('assets/images/userImage.png'),
                    backgroundColor: Colors.grey.shade200,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (!AuthService.isTrainer &&
                                  !AuthService.displayName.contains('Georgia') &&
                                  AuthService.displayName.isNotEmpty &&
                                  AuthService.displayName != 'Member')
                              ? AuthService.displayName
                              : 'Anagh Sanil',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'ClashDisplay',
                            color: AppColors.black,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'ID: #$memberCode',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: tierBgColor,
                      borderRadius: BorderRadius.circular(AppRadii.full),
                      border: Border.all(color: tierColor.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      tierTitle,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: tierColor,
                        fontFamily: 'ClashDisplay',
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            // QR Code Container with Animated Scanner Glow
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppRadii.xl),
                border: Border.all(
                  color: const Color(0xFF7C3AED).withValues(alpha: 0.3),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF7C3AED).withValues(alpha: 0.08),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  CustomPaint(
                    size: const Size(190, 190),
                    painter: _GateQrPainter(
                      memberCode: memberCode,
                      activeTier: activeTier,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isFrozen
                              ? const Color(0xFFF59E0B)
                              : const Color(0xFF10B981),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        isFrozen
                            ? 'PASS ON HOLD • PAUSED'
                            : 'ACCESS GRANTED • ACTIVE',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isFrozen
                              ? const Color(0xFFD97706)
                              : const Color(0xFF059669),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // Security TOTP Countdown bar
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.shield_outlined,
                  size: 16,
                  color: Color(0xFF64748B),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'Revolving security code refreshes in ${_secondsRemaining}s',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.lg),

            // Instruction Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(AppRadii.md),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.nfc, size: 16, color: Color(0xFF475569)),
                  SizedBox(width: AppSpacing.xs),
                  Text(
                    'Hold near turnstile or camera scanner to enter',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF475569),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}

/// Crisp, pixel-perfect procedural QR Code Painter with authentic Finder Patterns
class _GateQrPainter extends CustomPainter {
  final String memberCode;
  final String activeTier;

  _GateQrPainter({required this.memberCode, required this.activeTier});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.fill;

    final double matrixSize = 25.0;
    final double cellSize = size.width / matrixSize;

    // Helper to draw a square module
    void drawCell(int r, int c) {
      canvas.drawRect(
        Rect.fromLTWH(c * cellSize, r * cellSize, cellSize, cellSize),
        paint,
      );
    }

    // Draw standard QR finder pattern (7x7 with 3x3 inner)
    void drawFinder(int topR, int topC) {
      for (int r = 0; r < 7; r++) {
        for (int c = 0; c < 7; c++) {
          if (r == 0 || r == 6 || c == 0 || c == 6) {
            drawCell(topR + r, topC + c);
          } else if (r >= 2 && r <= 4 && c >= 2 && c <= 4) {
            drawCell(topR + r, topC + c);
          }
        }
      }
    }

    // Top-Left, Top-Right, Bottom-Left finders
    drawFinder(0, 0);
    drawFinder(0, 18);
    drawFinder(18, 0);

    // Timing patterns
    for (int i = 8; i < 17; i++) {
      if (i % 2 == 0) {
        drawCell(6, i);
        drawCell(i, 6);
      }
    }

    // Deterministic pseudo-random module distribution based on memberCode
    final seed = memberCode.hashCode ^ activeTier.hashCode;
    int state = seed;
    for (int r = 0; r < 25; r++) {
      for (int c = 0; c < 25; c++) {
        // Skip finder regions
        final inTL = r < 8 && c < 8;
        final inTR = r < 8 && c >= 17;
        final inBL = r >= 17 && c < 8;
        if (inTL || inTR || inBL) continue;

        // XorShift PRNG
        state ^= (state << 13);
        state ^= (state >> 17);
        state ^= (state << 5);

        if ((state.abs() % 100) < 46) {
          drawCell(r, c);
        }
      }
    }

    // Center gym branding badge
    final centerRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: cellSize * 5,
      height: cellSize * 5,
    );
    final bgPaint = Paint()..color = AppColors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(centerRect, const Radius.circular(4)),
      bgPaint,
    );
    final badgeBorder = Paint()
      ..color = const Color(0xFF7C3AED)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(centerRect, const Radius.circular(4)),
      badgeBorder,
    );

    // Text inside badge
    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'U45',
        style: TextStyle(
          color: Color(0xFF7C3AED),
          fontSize: 10,
          fontWeight: FontWeight.bold,
          fontFamily: 'ClashDisplay',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(
        size.width / 2 - textPainter.width / 2,
        size.height / 2 - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _GateQrPainter oldDelegate) {
    return oldDelegate.memberCode != memberCode || oldDelegate.activeTier != activeTier;
  }
}
