import 'dart:async';
import 'dart:ui';
import 'package:fitnessapp/app/theme/app_theme.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/auth/services/onboarding_service.dart';
import 'package:fitnessapp/features/profile/services/user_profile_service.dart';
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
            _handleSignedInOnboardingCheck(user);
          }
        }
      });
    } catch (_) {}
  }

  Future<void> _handleSignedInOnboardingCheck(User user) async {
    final provider = (user.appMetadata['provider']?.toString() ?? '').toLowerCase();
    // Email/phone sign-in and sign-up handle their own routing in LoginScreen/SignUpScreen.
    // Only OAuth (e.g. first-time Google/Apple sign-in) needs this post-signIn onboarding check.
    if (provider == 'email' || provider == 'phone') {
      return;
    }

    final email = (user.email ?? '').toLowerCase();
    final metaRole = (user.userMetadata?['role']?.toString() ?? '').toLowerCase();
    if (metaRole == 'admin' ||
        metaRole == 'trainer' ||
        email.startsWith('admin@') ||
        email.endsWith('@unit45gym.com') ||
        await AuthService.checkIsInvitedCoach(email)) {
      return;
    }

    if (OnboardingService.profileNotifier.value.completed) return;

    final authPhone = (user.phone ??
            user.userMetadata?['phone']?.toString() ??
            UserProfileService.currentProfile.phone)
        .trim();
    if (authPhone.isNotEmpty) return;

    // Check database tables (profiles & member_enrollments) before assuming phone is missing
    try {
      final client = Supabase.instance.client;
      final profileRow = await client
          .from('profiles')
          .select('phone, role')
          .eq('id', user.id)
          .maybeSingle();
      final dbRole = (profileRow?['role']?.toString() ?? '').toLowerCase();
      final dbPhone = (profileRow?['phone']?.toString() ?? '').trim();
      if (dbRole == 'admin' || dbRole == 'trainer' || dbPhone.isNotEmpty) {
        return;
      }

      final enrollRow = await client
          .from('member_enrollments')
          .select('phone')
          .eq('user_id', user.id)
          .limit(1)
          .maybeSingle();
      final enrollPhone = (enrollRow?['phone']?.toString() ?? '').trim();
      if (enrollPhone.isNotEmpty) {
        return;
      }
    } catch (_) {
      // On network failure, avoid forcing onboarding if DB couldn't be checked
      return;
    }

    AppRoutes.router.go(AppRoutes.onboarding);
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
