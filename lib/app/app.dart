import 'package:fitnessapp/core/widgets/app_background.dart';
import 'package:flutter/material.dart';
import 'routes.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fitness App',
      theme: ThemeData(
        fontFamily: 'Satoshi',
        textTheme: ThemeData.light().textTheme
            .apply(bodyColor: Colors.black, displayColor: Colors.black)
            .copyWith(bodyMedium: const TextStyle(fontWeight: FontWeight.w500)),
      ),
      builder: (context, child) {
        return AppBackground(child: child!);
      },

      initialRoute: '/',
      routes: AppRoutes.routes,
    );
  }
}
