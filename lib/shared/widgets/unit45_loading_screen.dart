import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

/// The 10 official motivational grit & fitness quotes from the Unit 45 loading screen
const List<String> kUnit45MotivationalQuotes = [
  'One rep at a time.',
  'Show up, even on the hard days.',
  'Start where you are. Build from there.',
  'Give this set your full attention.',
  'Progress takes practice.',
  'Trust the work you put in.',
  'Build strength you can carry into life.',
  'Make time for the person you’re becoming.',
  'A little better than last time is enough.',
  'Finish with the same focus you started with.',
];

/// Official Unit 45 Emblem spinner matching the exact CSS animation:
/// - Base mask: unit45_emblem_mask.png (#444444)
/// - Center radial highlight (#f1f1f1 49%, transparent 60%)
/// - Conic white light sweep (1.8s ease-in-out) masked strictly to the outer ring (50% -> 63%)
class Unit45EmblemSpinner extends StatefulWidget {
  final double size;

  const Unit45EmblemSpinner({
    super.key,
    this.size = 124,
  });

  @override
  State<Unit45EmblemSpinner> createState() => _Unit45EmblemSpinnerState();
}

class _Unit45EmblemSpinnerState extends State<Unit45EmblemSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildMaskImage() {
    return Image.asset(
      'assets/images/unit45_emblem_mask.png',
      width: widget.size,
      height: widget.size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Image.asset(
          'assets/images/unit45_emblem_white.png',
          width: widget.size,
          height: widget.size,
          fit: BoxFit.contain,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Unit 45 loading',
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          double sweepFraction;
          double sweepOpacity;

          // Matches keyframes sweep { 0%: 0deg, 75%-82%: 360deg opacity 1, 100%: opacity 0 }
          if (t <= 0.75) {
            final curvedT = Curves.easeInOut.transform((t / 0.75).clamp(0.0, 1.0));
            sweepFraction = curvedT;
            sweepOpacity = 1.0;
          } else if (t <= 0.82) {
            sweepFraction = 1.0;
            sweepOpacity = 1.0;
          } else {
            sweepFraction = 1.0;
            final fadeT = ((t - 0.82) / 0.18).clamp(0.0, 1.0);
            sweepOpacity = (1.0 - Curves.easeInOut.transform(fadeT)).clamp(0.0, 1.0);
          }

          return SizedBox(
            width: widget.size,
            height: widget.size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // 1. Base dark metallic emblem (#444444)
                Image.asset(
                  'assets/images/unit45_emblem_mask.png',
                  width: widget.size,
                  height: widget.size,
                  fit: BoxFit.contain,
                  color: const Color(0xFF444444),
                  errorBuilder: (context, error, stackTrace) {
                    return Image.asset(
                      'assets/images/unit45_emblem_white.png',
                      width: widget.size,
                      height: widget.size,
                      fit: BoxFit.contain,
                      color: const Color(0xFF444444),
                    );
                  },
                ),

                // 2. Center radial glow illumination (#f1f1f1 49%, transparent 60% of farthest-corner)
                // Using BlendMode.srcIn so transparent outer areas reveal Layer 1's #444444 ring!
                ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (bounds) {
                    return const RadialGradient(
                      center: Alignment.center,
                      radius: 0.7071,
                      colors: [
                        Color(0xFFF1F1F1),
                        Colors.transparent,
                      ],
                      stops: [0.49, 0.60],
                    ).createShader(bounds);
                  },
                  child: _buildMaskImage(),
                ),

                // 3. Conic sweep light (#f1f1f1) masked strictly to the outer ring (50% -> 63%)
                if (sweepFraction > 0.001 && sweepOpacity > 0.01)
                  ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (bounds) {
                      return const RadialGradient(
                        center: Alignment.center,
                        radius: 0.7071,
                        colors: [
                          Colors.transparent,
                          Colors.black,
                        ],
                        stops: [0.50, 0.63],
                      ).createShader(bounds);
                    },
                    child: ShaderMask(
                      blendMode: BlendMode.srcIn,
                      shaderCallback: (bounds) {
                        final currentSweep = sweepFraction.clamp(0.001, 1.0);
                        return SweepGradient(
                          center: Alignment.center,
                          startAngle: 0.0,
                          endAngle: 2 * pi,
                          transform: const GradientRotation(-pi / 2),
                          colors: [
                            Color(0xFFF1F1F1).withValues(alpha: sweepOpacity),
                            Color(0xFFF1F1F1).withValues(alpha: sweepOpacity),
                            Colors.transparent,
                            Colors.transparent,
                          ],
                          stops: [
                            0.0,
                            currentSweep,
                            (currentSweep + 0.002).clamp(0.0, 1.0),
                            1.0,
                          ],
                        ).createShader(bounds);
                      },
                      child: _buildMaskImage(),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Official Unit 45 Loading Widget matching https://unit45-loading-screen.inspiringdonkey8.chatgpt.site
/// and web/index.html 1:1 for seamless startup from initial HTML loader -> /splash -> app.
class Unit45LoadingWidget extends StatefulWidget {
  final double? logoSize;
  final String? subtitle;
  final bool showQuotes;
  final Duration quoteInterval;
  final Duration transitionDuration;
  final Color backgroundColor;
  final bool transparentBackground;

  const Unit45LoadingWidget({
    super.key,
    this.logoSize,
    this.subtitle,
    this.showQuotes = true,
    this.quoteInterval = const Duration(seconds: 4),
    this.transitionDuration = const Duration(milliseconds: 180),
    this.backgroundColor = const Color(0xFF090A0B),
    this.transparentBackground = false,
  });

  @override
  State<Unit45LoadingWidget> createState() => _Unit45LoadingWidgetState();
}

class _Unit45LoadingWidgetState extends State<Unit45LoadingWidget> {
  int _currentQuoteIndex = 0;
  Timer? _quoteTimer;

  @override
  void initState() {
    super.initState();
    if (widget.showQuotes && kUnit45MotivationalQuotes.isNotEmpty) {
      _startQuoteTimer();
    }
  }

  void _startQuoteTimer() {
    _quoteTimer?.cancel();
    _quoteTimer = Timer.periodic(widget.quoteInterval, (_) {
      if (!mounted) return;
      setState(() {
        _currentQuoteIndex =
            (_currentQuoteIndex + 1) % kUnit45MotivationalQuotes.length;
      });
    });
  }

  @override
  void dispose() {
    _quoteTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quoteText = kUnit45MotivationalQuotes.isNotEmpty
        ? kUnit45MotivationalQuotes[_currentQuoteIndex]
        : 'One rep at a time.';

    final screenWidth = MediaQuery.sizeOf(context).width;
    final resolvedLogoSize =
        widget.logoSize ?? (screenWidth * 0.34).clamp(102.0, 136.0);

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: widget.transparentBackground ? Colors.transparent : null,
        gradient: widget.transparentBackground
            ? null
            : const RadialGradient(
                center: Alignment.center,
                radius: 0.85,
                colors: [
                  Color(0xFF17191B),
                  Color(0xFF090A0B),
                ],
                stops: [0.0, 0.70],
              ),
      ),
      alignment: Alignment.center,
      child: Center(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: SizedBox(
              width: (screenWidth * 0.82).clamp(220.0, 448.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Animated Emblem Spinner (exact match to CSS clamp(102px, 34vw, 136px))
                  Unit45EmblemSpinner(size: resolvedLogoSize),

                  const SizedBox(height: 28),

                  // Rotating motivational quote with 180ms ease fade matching quotes.js
                  if (widget.showQuotes)
                    AnimatedSwitcher(
                      duration: widget.transitionDuration,
                      switchInCurve: Curves.easeInOut,
                      switchOutCurve: Curves.easeInOut,
                      transitionBuilder:
                          (Widget child, Animation<double> animation) {
                        return FadeTransition(opacity: animation, child: child);
                      },
                      child: Text(
                        quoteText,
                        key: ValueKey<int>(_currentQuoteIndex),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.5,
                          letterSpacing: 0.24,
                          color: Color(0xFFC1C4C7),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),

                  if (widget.subtitle != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      widget.subtitle!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.5),
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Standalone full-screen Scaffold rendering the Unit 45 loading animation
class Unit45LoadingScreen extends StatelessWidget {
  final String? subtitle;
  final bool showQuotes;

  const Unit45LoadingScreen({
    super.key,
    this.subtitle,
    this.showQuotes = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090A0B),
      body: Unit45LoadingWidget(
        subtitle: subtitle,
        showQuotes: showQuotes,
      ),
    );
  }
}

/// Loading overlay wrapper for screens during async operations
class Unit45LoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final Widget child;
  final String? message;

  const Unit45LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Positioned.fill(
            child: AnimatedOpacity(
              opacity: isLoading ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 300),
              child: Unit45LoadingWidget(
                subtitle: message,
                backgroundColor: const Color(0xFF090A0B),
              ),
            ),
          ),
      ],
    );
  }
}

/// Modal dialog helper for displaying Unit 45 loading during heavy async tasks
class Unit45LoadingDialog {
  static void show(BuildContext context, {String? message}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (context) => PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: const Color(0xFF0C0C10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 32),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
            child: Unit45LoadingWidget(
              logoSize: 110,
              subtitle: message,
              transparentBackground: true,
            ),
          ),
        ),
      ),
    );
  }

  static void hide(BuildContext context) {
    if (Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }
}
