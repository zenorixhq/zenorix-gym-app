import 'package:fitnessapp/features/inbody/presentation/screens/inbody_screen.dart';
import 'package:fitnessapp/features/nutrition/presentation/screens/nutrition_screen.dart';
import 'package:fitnessapp/features/workout/presentation/screens/workout_screen.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../widgets/app_bottom_navbar.dart';

class MainScreen extends StatefulWidget {
  final int initialIndex;

  const MainScreen({super.key, this.initialIndex = 0});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late int currentIndex;

  late final List<Widget> pages;
  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
    pages = [
      HomeScreen(
        onNavigateToInbody: () {
          setState(() {
            currentIndex = 1;
          });
        },
        onNavigateToNutrition: () {
          setState(() {
            currentIndex = 3;
          });
        },
      ),

      const InbodyScreen(),

      const WorkoutScreen(),
      const NutritionScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,

      body: Stack(
        children: [
          // SCREEN CONTENT
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.xl,
              left: AppSpacing.xl,
              right: AppSpacing.xl,
            ),
            child: IndexedStack(index: currentIndex, children: pages),
          ),

          // FLOATING NAVBAR
          Positioned(
            left: AppSpacing.xl,
            right: AppSpacing.xl,
            bottom: 0,

            child: SafeArea(
              minimum: const EdgeInsets.only(bottom: AppSpacing.xl),

              child: AppBottomNavbar(
                currentIndex: currentIndex,
                onTap: (index) {
                  setState(() {
                    currentIndex = index;
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
