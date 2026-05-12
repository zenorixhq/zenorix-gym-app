import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:fitnessapp/core/theme/app_colors.dart';

class ProActionButton extends StatelessWidget {
  final List<List<dynamic>> icon;
  final String text;
  final VoidCallback onTap;

  final Color backgroundColor;
  final Color borderColor;
  final EdgeInsetsGeometry padding;

  const ProActionButton({
    super.key,
    required this.icon,
    required this.text,
    required this.onTap,
    this.backgroundColor = const Color(0xFF371154),
    this.borderColor = const Color(0xFFC084FC),
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),

      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 28.5, sigmaY: 28.5),

        child: Container(
          decoration: BoxDecoration(
            color: backgroundColor.withValues(alpha: 0.7),

            borderRadius: BorderRadius.circular(12),

            border: Border.all(color: borderColor, width: 2),

            image: DecorationImage(
              image: AssetImage('assets/images/navbar_bg.png'),
              fit: BoxFit.fill,
              opacity: 0.4,
            ),

            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(117, 47, 182, 0.25),
                blurRadius: 9.33,
              ),
              BoxShadow(
                color: Color.fromRGBO(159, 96, 219, 0.35),
                blurRadius: 28,
                spreadRadius: -4,
              ),
            ],
          ),

          child: Material(
            color: Colors.transparent,

            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),

              child: Padding(
                padding: padding,

                child: Row(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    HugeIcon(
                      icon: icon,
                      size: 16,
                      color: AppColors.white,
                      strokeWidth: 2.0,
                    ),

                    const SizedBox(width: 4),

                    Flexible(
                      child: Text(
                        text,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'ClashDisplay',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
