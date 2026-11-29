import 'package:fitnessapp/shared/widgets/unit45_floating_dock.dart';
import 'package:flutter/material.dart';

class AppBottomNavbar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const AppBottomNavbar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Unit45FloatingDock(
      currentIndex: currentIndex,
      onTap: onTap,
      items: const [
        Unit45DockItem(
          label: 'Home',
          icon: Icons.home_rounded,
        ),
        Unit45DockItem(
          label: 'InBody',
          activeSvg: 'assets/images/nav/pulse_fill.svg',
          inactiveSvg: 'assets/images/nav/pulse.svg',
        ),
        Unit45DockItem(
          label: 'Workout',
          activeSvg: 'assets/images/nav/dumbbell_fill.svg',
          inactiveSvg: 'assets/images/nav/dumbbell.svg',
        ),
        Unit45DockItem(
          label: 'Nutrition',
          activeSvg: 'assets/images/nav/nutrition_fill.svg',
          inactiveSvg: 'assets/images/nav/nutrition.svg',
        ),
      ],
    );
  }
}
