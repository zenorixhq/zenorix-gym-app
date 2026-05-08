import 'package:flutter/material.dart';

class AppBackground extends StatelessWidget {
  final Widget child;

  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base white background
        Positioned.fill(child: Container(color: Colors.white)),

        // TOP background image
        Positioned.fill(
          child: Column(
            children: [
              // TOP background image (50%)
              Expanded(
                child: Opacity(
                  opacity: 0.08,
                  child: Image.asset(
                    'assets/images/bg2.jpg',
                    fit: BoxFit.cover,
                    width: double.infinity,
                  ),
                ),
              ),
              // BOTTOM background image (50%)
              Expanded(
                child: Opacity(
                  opacity: 0.08,
                  child: Image.asset(
                    'assets/images/bg.jpg',
                    fit: BoxFit.cover,
                    width: double.infinity,
                  ),
                ),
              ),
            ],
          ),
        ),

        // App content
        child,
      ],
    );
  }
}
