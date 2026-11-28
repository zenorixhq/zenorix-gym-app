import 'package:fitnessapp/app/routes.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Stationary floating button positioned above the bottom navbar that opens
/// the shared Gym Community & Leaderboard screen for Client, Trainer, and Admin.
class CommunityFloatingButton extends StatelessWidget {
  const CommunityFloatingButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Gym Community & Leaderboard',
      child: Material(
        color: const Color(0xFFEDE9FE),
        elevation: 6,
        shadowColor: const Color(0xFF7C3AED).withValues(alpha: 0.28),
        shape: const CircleBorder(
          side: BorderSide(color: Color(0xFFD8B4FE), width: 1.5),
        ),
        child: InkWell(
          onTap: () => context.push(AppRoutes.community),
          customBorder: const CircleBorder(),
          child: const SizedBox(
            width: 52,
            height: 52,
            child: Icon(
              Icons.groups_rounded,
              color: Color(0xFF7C3AED),
              size: 26,
            ),
          ),
        ),
      ),
    );
  }
}
