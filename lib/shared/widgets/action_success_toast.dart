import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ActionSuccessToast extends StatelessWidget {
  final String imageAsset;
  final String title;
  final String message;
  final String badgeText;
  final String buttonText;
  final VoidCallback? onClose;

  const ActionSuccessToast({
    super.key,
    required this.imageAsset,
    required this.title,
    required this.message,
    required this.badgeText,
    this.buttonText = 'Awesome!',
    this.onClose,
  });

  /// Displays the success modal. Does NOT automatically close so the user
  /// can admire their progress and dismiss whenever they're ready.
  static Future<void> show({
    required BuildContext context,
    required String imageAsset,
    required String title,
    required String message,
    required String badgeText,
    String buttonText = 'Awesome!',
    VoidCallback? onClose,
    bool barrierDismissible = true,
    Duration? autoCloseDuration,
  }) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, animation, secondaryAnimation) {
        if (autoCloseDuration != null) {
          Future.delayed(autoCloseDuration, () {
            if (context.mounted) {
              context.pop();
              onClose?.call();
            }
          });
        }
        return ActionSuccessToast(
          imageAsset: imageAsset,
          title: title,
          message: message,
          badgeText: badgeText,
          buttonText: buttonText,
          onClose: onClose,
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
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
      child: Stack(
        children: [
          // Background dim overlay - tap outside to close
          Positioned.fill(
            child: GestureDetector(
              onTap: () {
                if (context.mounted) {
                  context.pop();
                  onClose?.call();
                }
              },
              child: Container(
                color: Colors.black.withValues(alpha: 0.55),
              ),
            ),
          ),

          // Modal Card
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 36),
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadii.xl),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 30,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Space for overlapping top artwork
                        const SizedBox(height: 52),

                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'ClashDisplay',
                            color: AppColors.textPrimary,
                          ),
                        ),

                        const SizedBox(height: AppSpacing.sm),

                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),

                        const SizedBox(height: AppSpacing.lg),

                        // Achievement Badge Pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3E8FF),
                            border: Border.all(
                              color: const Color(0xFFC084FC),
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(AppRadii.full),
                          ),
                          child: Text(
                            badgeText,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'ClashDisplay',
                              color: Color(0xFF7E22CE),
                            ),
                          ),
                        ),

                        const SizedBox(height: AppSpacing.xl),

                        // Prominent Close / Continue Button
                        SizedBox(
                          width: double.infinity,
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
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppRadii.lg),
                              ),
                            ),
                            child: Text(
                              buttonText,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'ClashDisplay',
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Close 'X' Button at the top-right of the card
                  Positioned(
                    top: 48,
                    right: 12,
                    child: IconButton(
                      icon: const Icon(
                        Icons.close,
                        size: 20,
                        color: Color(0xFF94A3B8),
                      ),
                      splashRadius: 20,
                      onPressed: () {
                        if (context.mounted) {
                          context.pop();
                          onClose?.call();
                        }
                      },
                    ),
                  ),

                  // Top overlapping image artwork
                  Positioned(
                    top: 0,
                    child: Image.asset(
                      imageAsset,
                      width: 120,
                      height: 95,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) {
                        return Container(
                          width: 82,
                          height: 82,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF7C3AED)
                                    .withValues(alpha: 0.4),
                                blurRadius: 20,
                                offset: const Offset(0, 6),
                              ),
                            ],
                            border: Border.all(color: Colors.white24, width: 2),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.check_rounded,
                              size: 46,
                              color: Colors.white,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
