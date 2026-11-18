import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class ProActionButton extends StatelessWidget {
  final List<List<dynamic>>? icon;
  final String text;
  final VoidCallback onTap;
  final bool isLoading;

  final Color backgroundColor;
  final Color borderColor;
  final EdgeInsetsGeometry padding;
  final double fontSize;
  final double radius;

  const ProActionButton({
    super.key,
    this.icon,
    required this.text,
    required this.onTap,
    this.isLoading = false,
    this.backgroundColor = const Color(0xFF371154),
    this.borderColor = const Color(0xFFC084FC),
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.smd,
    ),
    this.fontSize = 12,
    this.radius = AppRadii.md,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        decoration: BoxDecoration(
            color: backgroundColor.withValues(alpha: 0.7),

            borderRadius: BorderRadius.circular(radius),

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
              onTap: isLoading ? null : onTap,
              borderRadius: BorderRadius.circular(radius),

              child: Padding(
                padding: padding,

                child: isLoading
                    ? Center(
                        child: SizedBox(
                          height: fontSize > 0 ? fontSize + 4 : 18,
                          width: fontSize > 0 ? fontSize + 4 : 18,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,

                        children: [
                          if (icon != null) ...[
                            HugeIcon(
                              icon: icon!,
                              size: 16,
                              color: AppColors.white,
                              strokeWidth: 2.0,
                            ),

                            const SizedBox(width: AppSpacing.xs),
                          ],
                          Flexible(
                            child: Text(
                              text,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: fontSize,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'ClashDisplay',
                                height: 1.0,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      );
  }
}
