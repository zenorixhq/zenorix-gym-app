import 'package:fitnessapp/features/inbody/presentation/screens/inbody_screen.dart';
import 'package:fitnessapp/features/nutrition/presentation/screens/nutrition_screen.dart';
import 'package:fitnessapp/features/workout/presentation/screens/workout_screen.dart';
import 'package:flutter/material.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../widgets/app_bottom_navbar.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int currentIndex = 0;

  late final List<Widget> pages;
  @override
  void initState() {
    super.initState();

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
            padding: const EdgeInsets.only(top: 16, left: 16, right: 16),
            child: IndexedStack(index: currentIndex, children: pages),
          ),

          // FLOATING NAVBAR
          Positioned(
            left: 16,
            right: 16,
            bottom: 0,

            child: SafeArea(
              minimum: const EdgeInsets.only(bottom: 16),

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
