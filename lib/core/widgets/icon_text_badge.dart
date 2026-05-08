import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class IconTextBadge extends StatelessWidget {
  final String text;
  // final Widget icon;

  final Color backgroundColor;
  final Color borderColor;
  final Color contentColor;

  const IconTextBadge({
    super.key,
    required this.text,

    // required this.icon,
    this.backgroundColor = const Color(0xFFF5F5F5),
    this.borderColor = const Color.fromRGBO(239, 239, 244, 1),
    this.contentColor = Colors.black87,
  });

  @override
  Widget build(BuildContext context) {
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
          // Icon(icon, size: 12, color: contentColor),
          HugeIcon(
            icon: HugeIcons.strokeRoundedTarget02,
            size: 12.0,
            color: contentColor,
            strokeWidth: 1.5,
          ),
          const SizedBox(width: 4),

          Text(
            text.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: contentColor,
            ),
          ),
        ],
      ),
    );
  }
}
