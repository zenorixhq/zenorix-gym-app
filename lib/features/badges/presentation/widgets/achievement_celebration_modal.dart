import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/badges/services/badges_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AchievementCelebrationModal extends StatelessWidget {
  final String title;
  final String subtitle;
  final int xpReward;
  final IconData icon;
  final Color accentColor;
  final String tag;
  final String buttonText;
  final bool showTrophyCabinetLink;
  final VoidCallback? onClose;

  const AchievementCelebrationModal({
    super.key,
    required this.title,
    required this.subtitle,
    required this.xpReward,
    required this.icon,
    this.accentColor = const Color(0xFF7C3AED),
    this.tag = 'ACHIEVEMENT UNLOCKED',
    this.buttonText = 'Awesome!',
    this.showTrophyCabinetLink = true,
    this.onClose,
  });

  static Future<void> show({
    required BuildContext context,
    required String title,
    required String subtitle,
    required int xpReward,
    required IconData icon,
    Color accentColor = const Color(0xFF7C3AED),
    String tag = 'ACHIEVEMENT UNLOCKED',
    String buttonText = 'Awesome!',
    bool showTrophyCabinetLink = true,
    VoidCallback? onClose,
  }) {
    // Refresh badges state so the newly unlocked badge is immediately reflected
    BadgesService.refreshBadges();

    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withValues(alpha: 0.65),
      transitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (context, _, _) {
        return AchievementCelebrationModal(
          title: title,
          subtitle: subtitle,
          xpReward: xpReward,
          icon: icon,
          accentColor: accentColor,
          tag: tag,
          buttonText: buttonText,
          showTrophyCabinetLink: showTrophyCabinetLink,
          onClose: onClose,
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.85, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
            ),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              // Card Body
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 44),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  54,
                  AppSpacing.xl,
                  AppSpacing.xl,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 32,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Tag Chip
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3E8FF),
                        border: Border.all(
                          color: const Color(0xFFDDD6FE),
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(AppRadii.full),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.emoji_events_rounded,
                            size: 13,
                            color: Color(0xFF7C3AED),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            tag.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'ClashDisplay',
                              color: Color(0xFF7C3AED),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),

                    // Title
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'ClashDisplay',
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),

                    // Subtitle
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // XP Reward Pill
                    if (xpReward > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFAF5FF), Color(0xFFF3E8FF)],
                          ),
                          border: Border.all(
                            color: const Color(0xFFE9D5FF),
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(AppRadii.full),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.bolt_rounded,
                              size: 16,
                              color: Color(0xFFF59E0B),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '+$xpReward XP Added',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                fontFamily: 'ClashDisplay',
                                color: Color(0xFF7C3AED),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: AppSpacing.xl),

                    // Primary Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          if (context.mounted) {
                            context.pop();
                            onClose?.call();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7C3AED),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadii.lg),
                          ),
                        ),
                        child: Text(
                          buttonText,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'ClashDisplay',
                          ),
                        ),
                      ),
                    ),

                    // Link to Trophy Cabinet
                    if (showTrophyCabinetLink) ...[
                      const SizedBox(height: AppSpacing.xs),
                      TextButton(
                        onPressed: () {
                          if (context.mounted) {
                            context.pop();
                            context.push(AppRoutes.badges);
                          }
                        },
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'View in Trophy Cabinet',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF64748B),
                                fontFamily: 'ClashDisplay',
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 13,
                              color: Color(0xFF64748B),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Close 'X' Button at top-right
              Positioned(
                top: 52,
                right: 12,
                child: IconButton(
                  icon: const Icon(
                    Icons.close,
                    size: 18,
                    color: Color(0xFF94A3B8),
                  ),
                  splashRadius: 18,
                  onPressed: () {
                    if (context.mounted) {
                      context.pop();
                      onClose?.call();
                    }
                  },
                ),
              ),

              // Top Overlapping Glowing Badge Icon
              Positioned(
                top: 0,
                child: Container(
                  width: 86,
                  height: 86,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        accentColor.withValues(alpha: 0.9),
                        accentColor,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(
                      color: Colors.white,
                      width: 3.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withValues(alpha: 0.4),
                        blurRadius: 20,
                        spreadRadius: 3,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      icon,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
