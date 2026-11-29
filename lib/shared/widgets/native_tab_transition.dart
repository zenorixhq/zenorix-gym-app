import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// App-only (!kIsWeb) directional tab transition wrapper for IndexedStack.
/// Preserves every tab's state inside IndexedStack while animating directional
/// slide, fade, and subtle scale whenever [currentIndex] changes on mobile.
class NativeIndexedTabTransition extends StatefulWidget {
  final int currentIndex;
  final Widget child;
  final Duration duration;

  const NativeIndexedTabTransition({
    super.key,
    required this.currentIndex,
    required this.child,
    this.duration = const Duration(milliseconds: 280),
  });

  @override
  State<NativeIndexedTabTransition> createState() =>
      _NativeIndexedTabTransitionState();
}

class _NativeIndexedTabTransitionState extends State<NativeIndexedTabTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int _direction = 1; // 1 = forward (right -> left), -1 = back (left -> right)

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: 1.0,
    );
  }

  @override
  void didUpdateWidget(NativeIndexedTabTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex != oldWidget.currentIndex) {
      _direction = widget.currentIndex >= oldWidget.currentIndex ? 1 : -1;
      if (!kIsWeb) {
        HapticFeedback.selectionClick();
      }
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );

    return FadeTransition(
      opacity: Tween<double>(begin: 0.25, end: 1.0).animate(curved),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0.06 * _direction, 0.0),
          end: Offset.zero,
        ).animate(curved),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.985, end: 1.0).animate(curved),
          child: widget.child,
        ),
      ),
    );
  }
}

/// App-only (!kIsWeb) directional switcher for tab views rendered by index.
/// On web (kIsWeb), renders [child] directly with zero overhead or visual change.
/// Shared AnimatedSwitcher layout builder that anchors switching pages to the
/// top edge while using loose fit so it works inside both bounded and
/// unbounded (ScrollView -> Column) parents without layout errors.
Widget topAlignedSwitcherLayout(
  Widget? currentChild,
  List<Widget> previousChildren,
) {
  return Stack(
    alignment: Alignment.topCenter,
    children: [
      ...previousChildren,
      ?currentChild,
    ],
  );
}

class NativeTabSwitcher extends StatefulWidget {
  final int tabIndex;
  final Widget child;
  final Duration duration;
  final bool verticalSubtle;

  const NativeTabSwitcher({
    super.key,
    required this.tabIndex,
    required this.child,
    this.duration = const Duration(milliseconds: 260),
    this.verticalSubtle = false,
  });

  @override
  State<NativeTabSwitcher> createState() => _NativeTabSwitcherState();
}

class _NativeTabSwitcherState extends State<NativeTabSwitcher> {
  int _previousIndex = 0;
  int _direction = 1;

  @override
  void initState() {
    super.initState();
    _previousIndex = widget.tabIndex;
  }

  @override
  void didUpdateWidget(NativeTabSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.tabIndex != _previousIndex) {
      _direction = widget.tabIndex >= _previousIndex ? 1 : -1;
      _previousIndex = widget.tabIndex;
      if (!kIsWeb) {
        HapticFeedback.selectionClick();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: widget.duration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: topAlignedSwitcherLayout,
      transitionBuilder: (child, animation) {
        final beginOffset = widget.verticalSubtle
            ? const Offset(0.0, 0.03)
            : Offset(0.055 * _direction, 0.0);

        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: beginOffset,
              end: Offset.zero,
            ).animate(animation),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.985, end: 1.0).animate(animation),
              child: child,
            ),
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey<int>(widget.tabIndex),
        child: widget.child,
      ),
    );
  }
}
