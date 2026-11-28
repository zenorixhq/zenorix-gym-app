import 'dart:async';
import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/shared/widgets/unit45_loading_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Official Unit 45 App Launch Splash Screen
///
/// Displays the illuminated brand logo animation alongside randomly selected
/// motivational quotes, then smoothly navigates to the authenticated destination
/// (Coach Studio / Member Home) or the Login Screen.
class SplashScreen extends StatefulWidget {
  final Duration displayDuration;

  const SplashScreen({
    super.key,
    this.displayDuration = const Duration(milliseconds: 1800),
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.displayDuration, _proceedToApp);
  }

  void _proceedToApp() {
    if (!mounted) return;
    if (AuthService.isAuthenticated) {
      if (AuthService.isAdmin) {
        context.go(AppRoutes.adminPanel);
      } else if (AuthService.isTrainer) {
        context.go(AppRoutes.coachStudio);
      } else {
        context.go(AppRoutes.home);
      }
    } else {
      context.go(AppRoutes.login);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF090A0B),
      body: Unit45LoadingWidget(),
    );
  }
}
