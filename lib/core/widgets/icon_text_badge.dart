import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class IconTextBadge extends StatelessWidget {
  final String text;
  final dynamic icon;

  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;
  final Color iconColor;

  const IconTextBadge({
    super.key,
    required this.text,

    this.icon,
    this.backgroundColor = const Color(0xFFF5F5F5),
    this.borderColor = const Color.fromRGBO(239, 239, 244, 1),
    this.textColor = Colors.black87,
    this.iconColor = Colors.black87,
  });

  @override
  Widget build(BuildContext context) {
    final finalIcon = icon ?? HugeIcons.strokeRoundedTarget02;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),

      decoration: BoxDecoration(
        color: backgroundColor,

        border: Border.all(color: borderColor, width: 1),

        borderRadius: BorderRadius.circular(8),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon(icon, size: 12, color: textColor),
          HugeIcon(
            icon: finalIcon,
            size: 12.0,
            color: iconColor,
            strokeWidth: 2.0,
          ),
          const SizedBox(width: 4),

          Text(
            text.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
