import 'package:fitnessapp/shared/layout/main_screen.dart';
import 'package:flutter/material.dart';
// import '../features/home/presentation/screens/home_screen.dart';

class AppRoutes {
  static Map<String, WidgetBuilder> routes = {
    '/': (context) => const MainScreen(),
  };
}