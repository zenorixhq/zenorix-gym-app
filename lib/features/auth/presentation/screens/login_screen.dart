import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:fitnessapp/shared/widgets/unit45_loading_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String _selectedRole = 'client'; // 'client' or 'trainer'
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final response = await AuthService.signIn(
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (!mounted) return;

      if (response.user != null || AuthService.isAuthenticated) {
        if (response.user != null) {
          await ProfileImageService.syncForCurrentUser(user: response.user);
        }
        if (!mounted) return;
        final targetIsAdmin = AuthService.isAdmin || _selectedRole == 'admin';
        final targetIsTrainer = AuthService.isTrainer || _selectedRole == 'trainer';
        if (targetIsAdmin) {
          context.go(AppRoutes.adminPanel);
        } else if (targetIsTrainer) {
          context.go(AppRoutes.coachStudio);
        } else {
          context.go(AppRoutes.home);
        }
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Login failed: ${e.toString()}'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _quickLogin({
    required String email,
    required String password,
    required String role,
  }) async {
    setState(() => _selectedRole = role);
    _emailController.text = email;
    _passwordController.text = password;
    await _handleLogin();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      body: Unit45LoadingOverlay(
        isLoading: _isLoading,
        message: 'AUTHENTICATING WITH UNIT 45',
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xxl,
              vertical: AppSpacing.xl,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  // Official UNIT 45 Logo Header
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/images/unit45_logo_transparent_white.png',
                      height: 26,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  Text(
                    _selectedRole == 'admin'
                        ? 'Owner & Admin'
                        : (_selectedRole == 'trainer'
                            ? 'Trainer Sign In'
                            : 'Welcome Back'),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'ClashDisplay',
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _selectedRole == 'admin'
                        ? 'Unit 45 Operations, Revenue, Members & Staff'
                        : (_selectedRole == 'trainer'
                            ? 'Welcome back Coach! Manage classes & athletes'
                            : 'Sign in to your Unit 45 gym account'),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Role Selector
                  Container(
                    height: 46,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0).withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedRole = 'client'),
                            child: Container(
                              decoration: BoxDecoration(
                                color: _selectedRole == 'client'
                                    ? Colors.white
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(9),
                                boxShadow: _selectedRole == 'client'
                                    ? [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.06),
                                          blurRadius: 4,
                                          offset: const Offset(0, 1),
                                        ),
                                      ]
                                    : null,
                              ),
                              alignment: Alignment.center,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.person_rounded,
                                    size: 15,
                                    color: _selectedRole == 'client'
                                        ? const Color(0xFF7A4DF2)
                                        : const Color(0xFF64748B),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Member',
                                    style: TextStyle(
                                      fontFamily: 'ClashDisplay',
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12.5,
                                      color: _selectedRole == 'client'
                                          ? const Color(0xFF0F172A)
                                          : const Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedRole = 'trainer'),
                            child: Container(
                              decoration: BoxDecoration(
                                color: _selectedRole == 'trainer'
                                    ? Colors.white
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(9),
                                boxShadow: _selectedRole == 'trainer'
                                    ? [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.06),
                                          blurRadius: 4,
                                          offset: const Offset(0, 1),
                                        ),
                                      ]
                                    : null,
                              ),
                              alignment: Alignment.center,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  HugeIcon(
                                    icon: HugeIcons.strokeRoundedCrown,
                                    size: 15,
                                    color: _selectedRole == 'trainer'
                                        ? const Color(0xFFD4B151)
                                        : const Color(0xFF64748B),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Trainer',
                                    style: TextStyle(
                                      fontFamily: 'ClashDisplay',
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12.5,
                                      color: _selectedRole == 'trainer'
                                          ? const Color(0xFF0F172A)
                                          : const Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedRole = 'admin'),
                            child: Container(
                              decoration: BoxDecoration(
                                color: _selectedRole == 'admin'
                                    ? Colors.white
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(9),
                                boxShadow: _selectedRole == 'admin'
                                    ? [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.06),
                                          blurRadius: 4,
                                          offset: const Offset(0, 1),
                                        ),
                                      ]
                                    : null,
                              ),
                              alignment: Alignment.center,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.admin_panel_settings_rounded,
                                    size: 15,
                                    color: _selectedRole == 'admin'
                                        ? const Color(0xFF683AD1)
                                        : const Color(0xFF64748B),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Admin',
                                    style: TextStyle(
                                      fontFamily: 'ClashDisplay',
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12.5,
                                      color: _selectedRole == 'admin'
                                          ? const Color(0xFF0F172A)
                                          : const Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Email Field
                  const Text('EMAIL', style: AppTypography.sectionLabel),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      border: Border.all(color: Colors.black12, width: 0.5),
                    ),
                    child: TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                        hintText: _selectedRole == 'admin'
                            ? 'admin@unit45gym.com'
                            : (_selectedRole == 'trainer'
                                ? 'coach@unit45gym.com'
                                : 'member@unit45.com'),
                        hintStyle: const TextStyle(color: Colors.black26),
                        prefixIcon: const HugeIcon(
                          icon: HugeIcons.strokeRoundedMail01,
                          size: 20,
                          color: AppColors.textMuted,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: 16,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your email';
                        }
                        if (!value.contains('@')) {
                          return 'Please enter a valid email address';
                        }
                        return null;
                      },
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // Password Field
                  const Text('PASSWORD', style: AppTypography.sectionLabel),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      border: Border.all(color: Colors.black12, width: 0.5),
                    ),
                    child: TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                        hintText: '••••••••',
                        hintStyle: const TextStyle(color: Colors.black26),
                        prefixIcon: const HugeIcon(
                          icon: HugeIcons.strokeRoundedLockPassword,
                          size: 20,
                          color: AppColors.textMuted,
                        ),
                        suffixIcon: IconButton(
                          icon: HugeIcon(
                            icon: _obscurePassword
                                ? HugeIcons.strokeRoundedViewOffSlash
                                : HugeIcons.strokeRoundedView,
                            size: 18,
                            color: AppColors.textMuted,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: 16,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    child: _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF9132DB),
                            ),
                          )
                        : ProActionButton(
                            text: 'Sign In',
                            fontSize: 16,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            onTap: _handleLogin,
                          ),
                  ),

                  const SizedBox(height: 24),

                  // Quick Demo Accounts Divider
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 1,
                          color: Colors.black.withValues(alpha: 0.08),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'OR QUICK DEMO LOGIN',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          height: 1,
                          color: Colors.black.withValues(alpha: 0.08),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Quick login options
                  Row(
                    children: [
                      // Trainer button
                      Expanded(
                        child: InkWell(
                          onTap: _isLoading
                              ? null
                              : () => _quickLogin(
                                    email: 'georgia@unit45gym.com',
                                    password: 'Password123',
                                    role: 'trainer',
                                  ),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 11,
                              horizontal: 10,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF251738),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFD4B151),
                                width: 1.4,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFD4B151).withValues(alpha: 0.15),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const HugeIcon(
                                  icon: HugeIcons.strokeRoundedCrown,
                                  size: 15,
                                  color: Color(0xFFD4B151),
                                ),
                                const SizedBox(width: 6),
                                const Text(
                                  'Coach Georgia',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFFAF7EE),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Client button
                      Expanded(
                        child: InkWell(
                          onTap: _isLoading
                              ? null
                              : () => _quickLogin(
                                    email: 'member@unit45.com',
                                    password: 'Password123',
                                    role: 'client',
                                  ),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 11,
                              horizontal: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.black.withValues(alpha: 0.12),
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const HugeIcon(
                                  icon: HugeIcons.strokeRoundedUser,
                                  size: 15,
                                  color: Color(0xFF9132DB),
                                ),
                                const SizedBox(width: 6),
                                const Text(
                                  'Client Anagh',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF16151A),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Admin / Owner Quick Demo Login
                  SizedBox(
                    width: double.infinity,
                    child: InkWell(
                      onTap: _isLoading
                          ? null
                          : () => _quickLogin(
                                email: 'admin@unit45gym.com',
                                password: 'Password123',
                                role: 'admin',
                              ),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 11,
                          horizontal: 12,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF330654), Color(0xFF683AD1)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.admin_panel_settings_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Admin / Club Owner Console',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'ClashDisplay',
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xxl),

                  // Switch to Sign Up
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account? ",
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          context.push(AppRoutes.signup);
                        },
                        child: const Text(
                          'Sign Up',
                          style: TextStyle(
                            color: Color(0xFF9132DB),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }
}
