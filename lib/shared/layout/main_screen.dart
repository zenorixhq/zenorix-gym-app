import 'package:fitnessapp/features/inbody/presentation/screens/inbody_screen.dart';
import 'package:fitnessapp/features/nutrition/presentation/screens/nutrition_screen.dart';
import 'package:fitnessapp/features/workout/presentation/screens/workout_screen.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/shared/widgets/native_tab_transition.dart';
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

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
  }

  @override
  void didUpdateWidget(MainScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialIndex != oldWidget.initialIndex) {
      setState(() {
        currentIndex = widget.initialIndex;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // SCREEN CONTENT (App-only smooth tab transitions)
          NativeIndexedTabTransition(
            currentIndex: currentIndex,
            child: IndexedStack(
              index: currentIndex,
              children: [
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
                NutritionScreen(key: ValueKey('nutrition-$currentIndex')),
              ],
            ),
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
