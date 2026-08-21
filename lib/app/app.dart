import 'package:fitnessapp/shared/widgets/app_background.dart';
import 'package:fitnessapp/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'routes.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fitness App',
      theme: AppTheme.lightTheme,
      builder: (context, child) {
        return AppBackground(child: child!);
      },

      initialRoute: '/',
      routes: AppRoutes.routes,
    );
  }
}
