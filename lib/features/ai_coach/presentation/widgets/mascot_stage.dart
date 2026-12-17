import 'dart:math' as math;

import 'package:flutter/material.dart';

enum MascotMood { idle, thinking, speaking, celebrating }

class LivingOrbPainter extends CustomPainter {
  final double phase;
  final MascotMood mood;

  const LivingOrbPainter({required this.phase, required this.mood});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.shortestSide * 0.42;

    final (c1, c2, c3) = switch (mood) {
      MascotMood.celebrating => (
          const Color(0xFFC4B5FD),
          const Color(0xFF7C3AED),
          const Color(0xFF3B0764),
        ),
      MascotMood.speaking => (
          const Color(0xFFA78BFA),
          const Color(0xFF6D28D9),
          const Color(0xFF1E1B4B),
        ),
      MascotMood.thinking => (
          const Color(0xFF93C5FD),
          const Color(0xFF7C3AED),
          const Color(0xFF1E1B4B),
        ),
      MascotMood.idle => (
          const Color(0xFFA78BFA),
          const Color(0xFF5B21B6),
          const Color(0xFF171523),
        ),
    };

    final amp = switch (mood) {
      MascotMood.speaking => 0.085,
      MascotMood.thinking => 0.06,
      MascotMood.celebrating => 0.075,
      MascotMood.idle => 0.025,
    };

    // Outer organic morphing silhouette
    final path = Path();
    const steps = 64;
    for (int i = 0; i <= steps; i++) {
      final theta = (i / steps) * math.pi * 2;
      final wave = math.sin(theta * 3 + phase * math.pi * 2) * amp +
          math.cos(theta * 2 - phase * math.pi * 2) * (amp * 0.6);
      final r = baseRadius * (1.0 + wave);
      final p = Offset(
        center.dx + r * math.cos(theta),
        center.dy + r * math.sin(theta),
      );
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();

    // Soft ambient aura
    final auraPaint = Paint()
      ..color = c2.withValues(alpha: mood == MascotMood.idle ? 0.22 : 0.36)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    canvas.drawPath(path, auraPaint);

    // Core 3D-shaded orb gradient
    final offsetX = math.cos(phase * math.pi * 2) * 0.25;
    final offsetY = math.sin(phase * math.pi * 2) * 0.25 - 0.15;
    final fillPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment(offsetX, offsetY),
        radius: 0.95,
        colors: [c1, c2, c3],
      ).createShader(Rect.fromCircle(center: center, radius: baseRadius * 1.15));
    canvas.drawPath(path, fillPaint);

    // Subtle specular highlight crescent
    final specCenter = Offset(
      center.dx - baseRadius * 0.28 + offsetX * 8,
      center.dy - baseRadius * 0.28 + offsetY * 8,
    );
    final specPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.32)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(specCenter, baseRadius * 0.24, specPaint);
  }

  @override
  bool shouldRepaint(covariant LivingOrbPainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.mood != mood;
}

class MascotStage extends StatefulWidget {
  final MascotMood mood;
  final VoidCallback? onTap;

  const MascotStage({super.key, required this.mood, this.onTap});

  @override
  State<MascotStage> createState() => _MascotStageState();
}

class _MascotStageState extends State<MascotStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: _durationFor(widget.mood),
    )..repeat();
  }

  Duration _durationFor(MascotMood mood) => switch (mood) {
        MascotMood.speaking => const Duration(milliseconds: 1400),
        MascotMood.thinking => const Duration(milliseconds: 1800),
        MascotMood.celebrating => const Duration(milliseconds: 1200),
        MascotMood.idle => const Duration(milliseconds: 4200),
      };

  @override
  void didUpdateWidget(covariant MascotStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood) {
      _ctrl.duration = _durationFor(widget.mood);
      _ctrl
        ..reset()
        ..repeat();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final statusText = switch (widget.mood) {
      MascotMood.thinking => 'Thinking...',
      MascotMood.speaking => 'Coach is responding...',
      MascotMood.celebrating => 'Action completed!',
      MascotMood.idle => 'Tap orb or pick an action below',
    };

    return GestureDetector(
      onTap: widget.onTap,
      child: SizedBox(
        height: 126,
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: _ctrl,
              builder: (context, _) {
                return CustomPaint(
                  size: const Size(86, 86),
                  painter: LivingOrbPainter(
                    phase: reduceMotion ? 0.15 : _ctrl.value,
                    mood: widget.mood,
                  ),
                );
              },
            ),
            const SizedBox(height: 6),
            Text(
              statusText,
              style: const TextStyle(
                fontFamily: 'Satoshi',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6221A8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact 50px breathing Living Orb button for the main app dock.
class MascotOrbButton extends StatefulWidget {
  final VoidCallback onTap;
  final double size;

  const MascotOrbButton({super.key, required this.onTap, this.size = 50});

  @override
  State<MascotOrbButton> createState() => _MascotOrbButtonState();
}

class _MascotOrbButtonState extends State<MascotOrbButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: 'Open Unit 45 AI Companion',
      button: true,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) {
            return CustomPaint(
              size: Size.square(widget.size),
              painter: LivingOrbPainter(
                phase: reduceMotion ? 0.15 : _ctrl.value,
                mood: MascotMood.idle,
              ),
            );
          },
        ),
      ),
    );
  }
}
