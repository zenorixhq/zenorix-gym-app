import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _isFieldFocused = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _emailFocus.addListener(_onFocusChange);
    _passwordFocus.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    final focused = _emailFocus.hasFocus || _passwordFocus.hasFocus;
    if (focused != _isFieldFocused && mounted) {
      setState(() => _isFieldFocused = focused);
    }
  }

  @override
  void dispose() {
    _emailFocus.removeListener(_onFocusChange);
    _passwordFocus.removeListener(_onFocusChange);
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || !email.contains('@') || password.isEmpty) {
      setState(() {
        _errorText = email.isEmpty || !email.contains('@')
            ? 'Enter a valid email address.'
            : 'Enter your password.';
      });
      return;
    }

    setState(() {
      _errorText = null;
      _isLoading = true;
    });

    try {
      final response = await AuthService.signIn(
        email: email,
        password: password,
      );

      if (!mounted) return;

      if (response.user != null || AuthService.isAuthenticated) {
        if (response.user != null) {
          await ProfileImageService.syncForCurrentUser(user: response.user);
        }
        if (!mounted) return;
        if (AuthService.isAdmin) {
          context.go(AppRoutes.adminPanel);
        } else if (AuthService.isTrainer) {
          context.go(AppRoutes.coachStudio);
        } else {
          context.go(AppRoutes.home);
        }
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      final msg = e.message.toLowerCase();
      setState(() {
        _errorText = msg.contains('invalid') || msg.contains('credentials')
            ? 'Incorrect email or password.'
            : e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorText = 'Unable to sign in. Please try again.';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showLegalSheet(String title, String body) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1C1C1E) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'ClashDisplay',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                body,
                style: TextStyle(
                  fontFamily: 'Satoshi',
                  fontSize: 15,
                  height: 1.5,
                  color: isDark
                      ? const Color(0xFF98989F)
                      : const Color(0xFF6C6C70),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? Colors.white : Colors.black,
                    foregroundColor: isDark ? Colors.black : Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Close',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleOAuth(OAuthProvider provider) async {
    setState(() {
      _errorText = null;
      _isLoading = true;
    });
    try {
      if (provider == OAuthProvider.google) {
        await AuthService.signInWithGoogle();
      } else {
        await AuthService.signInWithApple();
      }
    } on AuthException catch (e) {
      if (mounted) setState(() => _errorText = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _errorText = 'Unable to continue with ${provider.name}.');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showForgotPasswordSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ctrl = TextEditingController(text: _emailController.text.trim());
    bool sending = false;
    String? statusMsg;
    bool isErr = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF1C1C1E) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            24,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reset password',
                style: TextStyle(
                  fontFamily: 'ClashDisplay',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Enter your account email and we will send a reset link.',
                style: TextStyle(
                  fontFamily: 'Satoshi',
                  fontSize: 14,
                  color: isDark
                      ? const Color(0xFF98989F)
                      : const Color(0xFF6C6C70),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: ctrl,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: 'Email',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              if (statusMsg != null) ...[
                const SizedBox(height: 8),
                Text(
                  statusMsg!,
                  style: TextStyle(
                    fontSize: 13,
                    color: isErr
                        ? const Color(0xFFD70015)
                        : const Color(0xFF1F8A4C),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: sending
                      ? null
                      : () async {
                          final email = ctrl.text.trim();
                          if (email.isEmpty || !email.contains('@')) {
                            setSheetState(() {
                              statusMsg = 'Enter a valid email address.';
                              isErr = true;
                            });
                            return;
                          }
                          setSheetState(() {
                            sending = true;
                            statusMsg = null;
                          });
                          try {
                            await AuthService.resetPassword(email);
                            setSheetState(() {
                              sending = false;
                              statusMsg = 'Reset link sent to $email.';
                              isErr = false;
                            });
                          } catch (e) {
                            setSheetState(() {
                              sending = false;
                              statusMsg = e.toString();
                              isErr = true;
                            });
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? Colors.white : Colors.black,
                    foregroundColor: isDark ? Colors.black : Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: sending
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(
                          'Send reset link',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    ).whenComplete(ctrl.dispose);
  }

  void _showPhoneOtpSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final phoneCtrl = TextEditingController();
    final otpCtrl = TextEditingController();
    bool otpSent = false;
    bool busy = false;
    String? err;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF1C1C1E) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            24,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                otpSent ? 'Enter verification code' : 'Continue with phone',
                style: TextStyle(
                  fontFamily: 'ClashDisplay',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneCtrl,
                enabled: !otpSent,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  prefixText: '+91 ',
                  hintText: 'Phone number',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              if (otpSent) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: otpCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: '6-digit OTP',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
              if (err != null) ...[
                const SizedBox(height: 8),
                Text(
                  err!,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFFD70015),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: busy
                      ? null
                      : () async {
                          final digits = phoneCtrl.text.replaceAll(
                            RegExp(r'\D'),
                            '',
                          );
                          final fullPhone = '+91$digits';
                          setSheetState(() {
                            busy = true;
                            err = null;
                          });
                          try {
                            if (!otpSent) {
                              await AuthService.sendPhoneOtp(fullPhone);
                              setSheetState(() {
                                otpSent = true;
                                busy = false;
                              });
                            } else {
                              final res = await AuthService.verifyPhoneOtp(
                                phone: fullPhone,
                                token: otpCtrl.text.trim(),
                              );
                              if (!ctx.mounted) return;
                              Navigator.of(ctx).pop();
                              if (res.user != null && mounted) {
                                context.go(AppRoutes.home);
                              }
                            }
                          } catch (e) {
                            setSheetState(() {
                              busy = false;
                              err = e.toString();
                            });
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? Colors.white : Colors.black,
                    foregroundColor: isDark ? Colors.black : Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          otpSent ? 'Verify & sign in' : 'Send OTP',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    ).whenComplete(() {
      phoneCtrl.dispose();
      otpCtrl.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
    final surface = isDark ? const Color(0xFF1C1C1E) : const Color(0xFFFFFFFF);
    final label = isDark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    final label2 = isDark ? const Color(0xFF98989F) : const Color(0xFF6C6C70);
    final separator =
        isDark ? const Color(0xFF38383A) : const Color(0xFFE5E5EA);
    final accent = isDark ? const Color(0xFF8B5CF6) : const Color(0xFF7C3AED);
    final primaryBg =
        isDark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    final primaryFg =
        isDark ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
    final danger = isDark ? const Color(0xFFFF453A) : const Color(0xFFD70015);

    final hasError = _errorText != null;
    final fieldBorderColor =
        hasError ? danger : (_isFieldFocused ? accent : separator);
    final fieldBorderWidth = (hasError || _isFieldFocused) ? 2.0 : 0.5;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 64),

                    // Centered Unit 45 Emblem (dark in light mode, white in dark mode)
                    Center(
                      child: Image.asset(
                        isDark
                            ? 'assets/images/unit45_logo_transparent_white.png'
                            : 'assets/images/unit45_logo_transparent_dark.png',
                        height: 52,
                        fit: BoxFit.contain,
                      ),
                    ),

                    const SizedBox(height: 32),

                    Text(
                      'Welcome back',
                      style: TextStyle(
                        fontFamily: 'ClashDisplay',
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        height: 34 / 28,
                        color: label,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Sign in to your Unit 45 account',
                      style: TextStyle(
                        fontFamily: 'Satoshi',
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        height: 20 / 15,
                        color: label2,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Grouped Field (Email + Password, 12px radius, 52px rows, no leading icons)
                    AutofillGroup(
                      child: Container(
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: fieldBorderColor,
                            width: fieldBorderWidth,
                          ),
                        ),
                        child: Column(
                          children: [
                            SizedBox(
                              height: 52,
                              child: TextField(
                                controller: _emailController,
                                focusNode: _emailFocus,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [
                                  AutofillHints.email,
                                  AutofillHints.username,
                                ],
                                onChanged: (_) {
                                  if (_errorText != null) {
                                    setState(() => _errorText = null);
                                  }
                                },
                                style: TextStyle(
                                  fontFamily: 'Satoshi',
                                  fontSize: 17,
                                  color: label,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Email',
                                  hintStyle: TextStyle(
                                    fontFamily: 'Satoshi',
                                    fontSize: 17,
                                    color: label2,
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                ),
                              ),
                            ),
                            Divider(
                              height: 0.5,
                              thickness: 0.5,
                              color: separator,
                              indent: 16,
                            ),
                            SizedBox(
                              height: 52,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _passwordController,
                                      focusNode: _passwordFocus,
                                      obscureText: _obscurePassword,
                                      textInputAction: TextInputAction.done,
                                      autofillHints: const [
                                        AutofillHints.password,
                                      ],
                                      onSubmitted: (_) => _handleLogin(),
                                      onChanged: (_) {
                                        if (_errorText != null) {
                                          setState(() => _errorText = null);
                                        }
                                      },
                                      style: TextStyle(
                                        fontFamily: 'Satoshi',
                                        fontSize: 17,
                                        color: label,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'Password',
                                        hintStyle: TextStyle(
                                          fontFamily: 'Satoshi',
                                          fontSize: 17,
                                          color: label2,
                                        ),
                                        border: InputBorder.none,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Semantics(
                                    label: _obscurePassword
                                        ? 'Show password'
                                        : 'Hide password',
                                    button: true,
                                    child: SizedBox(
                                      width: 44,
                                      height: 44,
                                      child: IconButton(
                                        onPressed: () => setState(
                                          () => _obscurePassword =
                                              !_obscurePassword,
                                        ),
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                          size: 20,
                                          color: label2,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    if (_errorText != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _errorText!,
                        style: TextStyle(
                          fontFamily: 'Satoshi',
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: danger,
                        ),
                      ),
                    ],

                    const SizedBox(height: 6),

                    // Forgot password? right-aligned
                    Align(
                      alignment: Alignment.centerRight,
                      child: SizedBox(
                        height: 44,
                        child: TextButton(
                          onPressed: _showForgotPasswordSheet,
                          style: TextButton.styleFrom(
                            foregroundColor: accent,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                          ),
                          child: Text(
                            'Forgot password?',
                            style: TextStyle(
                              fontFamily: 'Satoshi',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: accent,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Primary Sign in button (52px, 14px radius, --primary-bg)
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryBg,
                          disabledBackgroundColor: primaryBg,
                          foregroundColor: primaryFg,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _isLoading
                            ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: primaryFg,
                                ),
                              )
                            : Text(
                                'Sign in',
                                style: TextStyle(
                                  fontFamily: 'Satoshi',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: primaryFg,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // "or" divider
                    Row(
                      children: [
                        Expanded(
                          child: Divider(
                            height: 0.5,
                            thickness: 0.5,
                            color: separator,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'or',
                            style: TextStyle(
                              fontFamily: 'Satoshi',
                              fontSize: 13,
                              color: label2,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            height: 0.5,
                            thickness: 0.5,
                            color: separator,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Continue with Google
                    _OutlineAuthButton(
                      label: 'Continue with Google',
                      icon: const _GoogleGIcon(size: 18),
                      borderColor: separator,
                      textColor: label,
                      onPressed: () => _handleOAuth(OAuthProvider.google),
                    ),

                    const SizedBox(height: 12),

                    // Continue with phone number
                    _OutlineAuthButton(
                      label: 'Continue with phone number',
                      icon: Icon(
                        Icons.phone_outlined,
                        size: 18,
                        color: label,
                      ),
                      borderColor: separator,
                      textColor: label,
                      onPressed: _showPhoneOtpSheet,
                    ),

                    // Continue with Apple (iOS only per design.md)
                    if (defaultTargetPlatform == TargetPlatform.iOS) ...[
                      const SizedBox(height: 12),
                      _OutlineAuthButton(
                        label: 'Continue with Apple',
                        icon: Icon(
                          Icons.apple_rounded,
                          size: 20,
                          color: label,
                        ),
                        borderColor: separator,
                        textColor: label,
                        onPressed: () => _handleOAuth(OAuthProvider.apple),
                      ),
                    ],

                    const Spacer(),
                    const SizedBox(height: 24),

                    // Legal line
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'By continuing, you agree to our ',
                          style: TextStyle(
                            fontFamily: 'Satoshi',
                            fontSize: 13,
                            color: label2,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _showLegalSheet(
                            'Terms of Service',
                            'By using the Unit 45 Fitness app, you agree to abide by studio membership policies, class booking rules, and respectful community conduct.',
                          ),
                          child: Text(
                            'Terms',
                            style: TextStyle(
                              fontFamily: 'Satoshi',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: label,
                            ),
                          ),
                        ),
                        Text(
                          ' and ',
                          style: TextStyle(
                            fontFamily: 'Satoshi',
                            fontSize: 13,
                            color: label2,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _showLegalSheet(
                            'Privacy Policy',
                            'Unit 45 Fitness stores your workouts, nutrition logs, and InBody composition scans securely for your personal training progress and never sells your data.',
                          ),
                          child: Text(
                            'Privacy Policy',
                            style: TextStyle(
                              fontFamily: 'Satoshi',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: label,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Bottom: New to Unit 45? Create account
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'New to Unit 45? ',
                          style: TextStyle(
                            fontFamily: 'Satoshi',
                            fontSize: 14,
                            color: label2,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => context.push(AppRoutes.onboarding),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              'Create account',
                              style: TextStyle(
                                fontFamily: 'Satoshi',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: accent,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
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

class _OutlineAuthButton extends StatelessWidget {
  final String label;
  final Widget icon;
  final Color borderColor;
  final Color textColor;
  final VoidCallback onPressed;

  const _OutlineAuthButton({
    required this.label,
    required this.icon,
    required this.borderColor,
    required this.textColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: icon,
        label: Text(
          label,
          style: TextStyle(
            fontFamily: 'Satoshi',
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.transparent,
          side: BorderSide(color: borderColor, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}

class _GoogleGIcon extends StatelessWidget {
  final double size;
  const _GoogleGIcon({this.size = 18});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _GoogleGPainter(),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.2;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -2.5, 1.85, false, paint);
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, 2.5, 1.35, false, paint);
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 0.7, 1.8, false, paint);
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -0.1, 0.85, false, paint);
    canvas.drawLine(
      Offset(size.width * 0.52, size.height * 0.5),
      Offset(size.width - stroke * 0.4, size.height * 0.5),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
