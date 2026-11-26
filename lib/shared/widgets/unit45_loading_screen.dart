import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

/// Curated motivational fitness & grit quotes for Unit 45
const List<String> kUnit45MotivationalQuotes = [
  'Discipline is choosing between what you want now and what you want most.',
  'The body achieves what the mind believes.',
  'Comfort is the enemy of progress. Push beyond your limits.',
  'Show up for yourself today so you can thank yourself tomorrow.',
  'Strength does not come from physical capacity. It comes from an indomitable will.',
  'Consistency is the DNA of mastery.',
  'Every rep is a deposit into your future self.',
  'Small daily improvements over time lead to stunning results.',
  'Pain is temporary. Quitting lasts forever.',
  'Your only limit is you. Break through.',
];

/// Premium Unit 45 animated loading widget featuring the illuminated logo animation
/// and automatically cycling motivational quotes with fade transitions.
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
    this.logoSize = 180,
    this.subtitle,
    this.showQuotes = true,
    this.quoteInterval = const Duration(seconds: 4),
    this.transitionDuration = const Duration(milliseconds: 600),
    this.backgroundColor = const Color(0xFF08080A),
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
        : 'Discipline breeds greatness.';

    return Container(
      color: widget.transparentBackground ? Colors.transparent : widget.backgroundColor,
      alignment: Alignment.center,
      child: Center(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Glowing Animated Logo
                SizedBox(
                  width: widget.logoSize,
                  height: widget.logoSize,
                  child: Image.asset(
                    'assets/images/unit45_loading.gif',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      // Fallback to static emblem if gif load is interrupted
                      return Image.asset(
                        'assets/images/unit45_emblem_white.png',
                        fit: BoxFit.contain,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),

                // Unit 45 Brand Label
                const Text(
                  'UNIT 45',
                  style: TextStyle(
                    fontFamily: 'ClashDisplay',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 3.5,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),

                // Accent Line
                Container(
                  width: 36,
                  height: 3,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF7A4DF2), Color(0xFFB388FF)],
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
                      color: Colors.white.withOpacity(0.6),
                      letterSpacing: 0.5,
                    ),
                  ),
                ],

                // Rotating motivational quote with smooth fade in/out
                if (widget.showQuotes) ...[
                  const SizedBox(height: 24),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: AnimatedSwitcher(
                      duration: widget.transitionDuration,
                      switchInCurve: Curves.easeInOut,
                      switchOutCurve: Curves.easeInOut,
                      transitionBuilder: (Widget child, Animation<double> animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: child,
                        );
                      },
                      child: Text(
                        '“$quoteText”',
                        key: ValueKey<int>(_currentQuoteIndex),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Satoshi',
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          fontStyle: FontStyle.italic,
                          color: Colors.white.withOpacity(0.85),
                          height: 1.5,
                          letterSpacing: 0.2,
                        ),
                      ),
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
      backgroundColor: const Color(0xFF08080A),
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
                backgroundColor: const Color(0xFF08080A).withOpacity(0.96),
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
      barrierColor: Colors.black.withOpacity(0.8),
      builder: (context) => PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: const Color(0xFF0C0C10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.white.withOpacity(0.08)),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 32),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
            child: Unit45LoadingWidget(
              logoSize: 140,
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
