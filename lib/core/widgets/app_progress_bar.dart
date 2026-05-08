import 'package:flutter/material.dart';

class AppProgressBar extends StatelessWidget {
  final double progress;

  final Color progressColor;
  final Color backgroundColor;

  final double height;
  final double radius;

  const AppProgressBar({
    super.key,
    required this.progress,

    this.progressColor = Colors.green,

    this.backgroundColor = const Color(0xFFF1F1F1),

    this.height = 14,
    this.radius = 4,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),

      child: LinearProgressIndicator(
        value: progress,
        minHeight: height,

        backgroundColor: backgroundColor,

        valueColor: AlwaysStoppedAnimation<Color>(
          progressColor,
        ),
      ),
    );
  }
}