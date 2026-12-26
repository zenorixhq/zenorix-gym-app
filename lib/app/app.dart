import 'dart:async';
import 'dart:ui';
import 'package:fitnessapp/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'routes.dart';

class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
      };
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  StreamSubscription<AuthState>? _authSub;

  @override
  void initState() {
    super.initState();
    try {
      _authSub = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
        if (data.event == AuthChangeEvent.passwordRecovery) {
          AppRoutes.router.go(AppRoutes.resetPassword);
        } else if (data.event == AuthChangeEvent.signedIn) {
          final user = data.session?.user;
          if (user != null) {
            final email = (user.email ?? '').toLowerCase();
            final role = (user.userMetadata?['role']?.toString() ?? '').toLowerCase();
            final isStaff = role == 'admin' ||
                role == 'trainer' ||
                email.startsWith('admin@') ||
                email.endsWith('@unit45gym.com');
            final phone = (user.phone ??
                    user.userMetadata?['phone']?.toString() ??
                    '')
                .trim();
            if (!isStaff && phone.isEmpty) {
              AppRoutes.router.go(AppRoutes.onboarding);
            }
          }
        }
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Unit 45',
      theme: AppTheme.lightTheme,
      scrollBehavior: const AppScrollBehavior(),
      routerConfig: AppRoutes.router,
    );
  }
}
