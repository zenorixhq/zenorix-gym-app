import 'dart:ui';

import 'package:flutter/material.dart';

class AppBottomNavbar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const AppBottomNavbar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  Widget buildNavIcon({
    required bool isSelected,
    required IconData activeIcon,
    required IconData inactiveIcon,
  }) {
    return AnimatedScale(
      scale: isSelected ? 1.2 : 1.0,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeInOut,
      child: Icon(isSelected ? activeIcon : inactiveIcon, size: 20),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),

        // OUTER GLOW / SHADOWS
        boxShadow: [
          BoxShadow(
            color: const Color.fromRGBO(182, 164, 47, 0.25),
            blurRadius: 9.33,
            spreadRadius: 1,
          ),

          BoxShadow(
            color: const Color.fromRGBO(219, 203, 96, 0.45),
            blurRadius: 18,
            spreadRadius: 2,
          ),
        ],
      ),

      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),

        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 28.5, sigmaY: 28.5),

          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),

              // BORDER
              border: Border.all(
                color: const Color.fromRGBO(206, 190, 85, 1),
                width: 2,
              ),

              // BACKGROUND IMAGE
              image: const DecorationImage(
                image: AssetImage('assets/images/navbar_bg.png'),
                fit: BoxFit.fill,
                opacity: 0.4,
                colorFilter: ColorFilter.mode(
                  Color(0xFF432600),
                  BlendMode.darken,
                ),
              ),
            ),

            child: Container(
              // padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),

                // INNER LIGHTING
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.06),
                    Colors.black.withValues(alpha: 0.08),
                  ],
                ),
              ),

              child: BottomNavigationBar(
                currentIndex: currentIndex,
                onTap: onTap,
                type: BottomNavigationBarType.fixed,

                backgroundColor: Colors.transparent,
                elevation: 0,

                selectedItemColor: Colors.white,
                unselectedItemColor: Colors.white70,

                selectedFontSize: 12,
                unselectedFontSize: 12,

                selectedLabelStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),

                unselectedLabelStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),

                items: [
                  BottomNavigationBarItem(
                    icon: buildNavIcon(
                      isSelected: currentIndex == 0,
                      activeIcon: Icons.home,
                      inactiveIcon: Icons.home_outlined,
                    ),
                    label: "Home",
                  ),

                  BottomNavigationBarItem(
                    icon: buildNavIcon(
                      isSelected: currentIndex == 1,
                      activeIcon: Icons.monitor_weight,
                      inactiveIcon: Icons.monitor_weight_outlined,
                    ),
                    label: "InBody",
                  ),

                  BottomNavigationBarItem(
                    icon: buildNavIcon(
                      isSelected: currentIndex == 2,
                      activeIcon: Icons.fitness_center,
                      inactiveIcon: Icons.fitness_center_outlined,
                    ),
                    label: "Workout",
                  ),

                  BottomNavigationBarItem(
                    icon: buildNavIcon(
                      isSelected: currentIndex == 3,
                      activeIcon: Icons.food_bank,
                      inactiveIcon: Icons.food_bank_outlined,
                    ),
                    label: "Nutrition",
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
