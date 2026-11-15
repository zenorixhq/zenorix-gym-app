import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/shared/widgets/app_network_image.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class ProfileMenuTile extends StatelessWidget {
  final dynamic icon;
  final Color? iconColor;
  final Color? iconBg;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final String? imageUrl;

  final bool showChevron;

  final bool? switchValue;
  final ValueChanged<bool>? onSwitchChanged;
  const ProfileMenuTile({
    super.key,
    this.icon,
    this.iconColor,
    this.iconBg,
    required this.title,
    this.subtitle,
    this.onTap,
    this.showChevron = true,
    this.switchValue,
    this.onSwitchChanged,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: 14,
          ),
          child: Row(
            children: [
              if (imageUrl != null)
                ClipOval(
                  child: AppNetworkImage(
                    imageUrl: imageUrl!,
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                  ),
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: icon is IconData
                          ? Icon(icon as IconData, size: 20, color: iconColor)
                          : (icon != null
                              ? HugeIcon(icon: icon, size: 24, color: iconColor)
                              : const SizedBox()),
                    ),
                  ),
                ),

              const SizedBox(width: AppSpacing.lg),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'ClashDisplay',
                        color: AppColors.black.withValues(alpha: 0.9),
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.black.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              if (switchValue != null && onSwitchChanged != null)
                SizedBox(
                  width: 40,
                  height: 15,
                  child: Transform.scale(
                    scale: 0.6,
                    alignment: Alignment.centerRight,
                    child: Switch(
                      value: switchValue!,
                      onChanged: onSwitchChanged,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      activeTrackColor: const Color(0xFF9E42E6),
                      inactiveTrackColor: AppColors.white,
                    ),
                  ),
                )
              else if (showChevron)
                Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: AppColors.black.withValues(alpha: 0.8),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
