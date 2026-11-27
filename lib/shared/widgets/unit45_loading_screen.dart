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

/// Premium Unit 45 Emblem spinner matching the official sweep animation:
/// Conic white light sweep (1.8s ease-in-out) across the circular track with center radial illumination.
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

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        double sweepFraction;
        double sweepOpacity;

        // Matches keyframes sweep { 0%: 0deg, 75%-82%: 360deg opacity 1, 100%: opacity 0 }
        if (t <= 0.75) {
          sweepFraction = t / 0.75;
          sweepOpacity = 1.0;
        } else if (t <= 0.82) {
          sweepFraction = 1.0;
          sweepOpacity = 1.0;
        } else {
          sweepFraction = 1.0;
          sweepOpacity = (1.0 - ((t - 0.82) / 0.18)).clamp(0.0, 1.0);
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

              // 2. Center radial glow illumination (#f1f1f1 49%, transparent 60%)
              ShaderMask(
                blendMode: BlendMode.srcATop,
                shaderCallback: (bounds) {
                  return const RadialGradient(
                    center: Alignment.center,
                    radius: 0.58,
                    colors: [
                      Color(0xFFF1F1F1),
                      Colors.transparent,
                    ],
                    stops: [0.49, 0.60],
                  ).createShader(bounds);
                },
                child: Image.asset(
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
                ),
              ),

              // 3. Conic sweep light (#f1f1f1) tracing the circular rim
              if (sweepFraction > 0.001 && sweepOpacity > 0.01)
                ShaderMask(
                  blendMode: BlendMode.srcATop,
                  shaderCallback: (bounds) {
                    final currentSweep = sweepFraction.clamp(0.001, 1.0);
                    return SweepGradient(
                      center: Alignment.center,
                      startAngle: -pi / 2,
                      endAngle: 3 * pi / 2,
                      colors: [
                        Color(0xFFF1F1F1).withOpacity(sweepOpacity),
                        Color(0xFFF1F1F1).withOpacity(sweepOpacity),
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
                  child: Image.asset(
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
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Official Unit 45 Loading Widget based on https://unit45-loading-screen.inspiringdonkey8.chatgpt.site
class Unit45LoadingWidget extends StatefulWidget {
  final double logoSize;
  final String? subtitle;
  final bool showQuotes;
  final Duration quoteInterval;
  final Duration transitionDuration;
  final Color backgroundColor;
  final bool transparentBackground;

  const Unit45LoadingWidget({
    super.key,
    this.logoSize = 124,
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
  final Random _random = Random();
  late int _currentQuoteIndex;
  Timer? _quoteTimer;

  @override
  void initState() {
    super.initState();
    _currentQuoteIndex = _random.nextInt(kUnit45MotivationalQuotes.length);
    if (widget.showQuotes && kUnit45MotivationalQuotes.isNotEmpty) {
      _startQuoteTimer();
    }
  }

  void _startQuoteTimer() {
    _quoteTimer?.cancel();
    _quoteTimer = Timer.periodic(widget.quoteInterval, (_) {
      if (!mounted) return;
      int nextIndex;
      if (kUnit45MotivationalQuotes.length > 1) {
        do {
          nextIndex = _random.nextInt(kUnit45MotivationalQuotes.length);
        } while (nextIndex == _currentQuoteIndex);
      } else {
        nextIndex = 0;
      }
      setState(() {
        _currentQuoteIndex = nextIndex;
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

    return Container(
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
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Animated Emblem Spinner
                Unit45EmblemSpinner(size: widget.logoSize),

                const SizedBox(height: 16),

                // Unit 45 Brand Title
                const Text(
                  'UNIT 45',
                  style: TextStyle(
                    fontFamily: 'ClashDisplay',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 3.5,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 16),

                // Rotating motivational quote with 180ms ease fade
                if (widget.showQuotes)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 380),
                    child: AnimatedSwitcher(
                      duration: widget.transitionDuration,
                      switchInCurve: Curves.easeInOut,
                      switchOutCurve: Curves.easeInOut,
                      transitionBuilder: (Widget child, Animation<double> animation) {
                        return FadeTransition(opacity: animation, child: child);
                      },
                      child: Text(
                        '“$quoteText”',
                        key: ValueKey<int>(_currentQuoteIndex),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Satoshi',
                          fontSize: 16,
                          height: 1.5,
                          letterSpacing: 0.24,
                          color: Color(0xFFC1C4C7),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),

                if (widget.subtitle != null) ...[
                  const SizedBox(height: 14),
                  Text(
                    widget.subtitle!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Satoshi',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.6),
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ],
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
      body: SafeArea(
        child: Unit45LoadingWidget(
          subtitle: subtitle,
          showQuotes: showQuotes,
        ),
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
                backgroundColor: const Color(0xFF090A0B).withValues(alpha: 0.96),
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
