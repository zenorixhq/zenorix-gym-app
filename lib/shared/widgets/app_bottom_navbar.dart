import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_svg/flutter_svg.dart';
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
    required String activeIcon,
    required String inactiveIcon,
    IconData? fallbackIcon,
  }) {
    return AnimatedScale(
      scale: isSelected ? 1.15 : 1.0,
      duration: const Duration(milliseconds: 220),
      curve: kIsWeb ? Curves.easeInOut : Curves.easeOutBack,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: isSelected
            ? const EdgeInsets.symmetric(horizontal: 12, vertical: 4)
            : const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: isSelected
            ? BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              )
            : null,
        child: fallbackIcon != null
            ? Icon(
                fallbackIcon,
                size: 20,
                color: isSelected ? Colors.white : Colors.white70,
              )
            : SvgPicture.asset(
                isSelected ? activeIcon : inactiveIcon,
                width: 20,
                height: 20,
                colorFilter: ColorFilter.mode(
                  isSelected ? Colors.white : Colors.white70,
                  BlendMode.srcIn,
                ),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.xl),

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
        borderRadius: BorderRadius.circular(AppRadii.xl),
        child: Container(
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.xl),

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
              // padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.xl),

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

              child: Theme(
                data: Theme.of(context).copyWith(
                  splashColor: Colors.white.withValues(alpha: 0.08),
                  highlightColor: Colors.white.withValues(alpha: 0.03),

                  splashFactory: InkRipple.splashFactory,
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
                        activeIcon: 'assets/images/nav/home_fill.svg',
                        inactiveIcon: 'assets/images/nav/home.svg',
                        fallbackIcon: currentIndex == 0
                            ? Icons.home_rounded
                            : Icons.home_outlined,
                      ),
                      label: "Home",
                    ),

                    BottomNavigationBarItem(
                      icon: buildNavIcon(
                        isSelected: currentIndex == 1,
                        activeIcon: 'assets/images/nav/pulse_fill.svg',

                        inactiveIcon: 'assets/images/nav/pulse.svg',
                      ),
                      label: "InBody",
                    ),

                    BottomNavigationBarItem(
                      icon: buildNavIcon(
                        isSelected: currentIndex == 2,
                        activeIcon: 'assets/images/nav/dumbbell_fill.svg',

                        inactiveIcon: 'assets/images/nav/dumbbell.svg',
                      ),
                      label: "Workout",
                    ),

                    BottomNavigationBarItem(
                      icon: buildNavIcon(
                        isSelected: currentIndex == 3,
                        activeIcon: 'assets/images/nav/nutrition_fill.svg',

                        inactiveIcon: 'assets/images/nav/nutrition.svg',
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
