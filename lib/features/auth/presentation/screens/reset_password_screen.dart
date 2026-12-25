import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _codeSent = false;
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorText;

  bool get _hasRecoverySession {
    try {
      return Supabase.instance.client.auth.currentUser != null;
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _errorText = 'Enter a valid email address.');
      return;
    }
    setState(() {
      _errorText = null;
      _isLoading = true;
    });
    try {
      await AuthService.resetPassword(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Reset link sent to $email. Check your inbox.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.pop();
    } on AuthException catch (e) {
      if (mounted) setState(() => _errorText = e.message);
    } catch (_) {
      if (mounted) setState(() => _errorText = 'Could not send reset code.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updatePassword() async {
    final email = _emailController.text.trim();
    final code = _codeController.text.trim();
    final newPass = _passwordController.text;
    final hasSession = _hasRecoverySession;

    if (!hasSession && code.length < 6) {
      setState(() => _errorText = 'Enter the 6-digit code from your email.');
      return;
    }
    if (newPass.length < 6) {
      setState(() => _errorText = 'Password must be at least 6 characters.');
      return;
    }

    setState(() {
      _errorText = null;
      _isLoading = true;
    });
    try {
      if (hasSession) {
        await Supabase.instance.client.auth.updateUser(
          UserAttributes(password: newPass),
        );
      } else {
        await AuthService.verifyRecoveryOtpAndSetPassword(
          email: email,
          token: code,
          newPassword: newPass,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password updated!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      if (hasSession) {
        context.go('/');
      } else {
        context.pop();
      }
    } on AuthException catch (e) {
      if (mounted) setState(() => _errorText = e.message);
    } catch (_) {
      if (mounted) setState(() => _errorText = 'Could not update password.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
    final primaryBg =
        isDark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    final primaryFg =
        isDark ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
    final danger = isDark ? const Color(0xFFFF453A) : const Color(0xFFD70015);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: Icon(Icons.arrow_back_ios, color: label, size: 20),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _codeSent ? 'Set new password' : 'Reset password',
                style: TextStyle(
                  fontFamily: 'ClashDisplay',
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: label,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _codeSent
                    ? 'Enter the 6-digit code sent to ${_emailController.text.trim()} and choose a new password.'
                    : 'Enter your account email to receive a 6-digit reset code.',
                style: TextStyle(
                  fontFamily: 'Satoshi',
                  fontSize: 15,
                  color: label2,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _errorText != null ? danger : separator,
                    width: _errorText != null ? 1.5 : 0.5,
                  ),
                ),
                child: Column(
                  children: [
                    SizedBox(
                      height: 52,
                      child: TextField(
                        controller: _emailController,
                        enabled: !_codeSent,
                        keyboardType: TextInputType.emailAddress,
                        style: TextStyle(fontSize: 17, color: label),
                        decoration: InputDecoration(
                          hintText: 'Email',
                          hintStyle: TextStyle(fontSize: 17, color: label2),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                      ),
                    ),
                    if (_codeSent) ...[
                      Divider(
                        height: 0.5,
                        thickness: 0.5,
                        color: separator,
                        indent: 16,
                      ),
                      SizedBox(
                        height: 52,
                        child: TextField(
                          controller: _codeController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(fontSize: 17, color: label),
                          decoration: InputDecoration(
                            hintText: '6-digit code',
                            hintStyle: TextStyle(fontSize: 17, color: label2),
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
                                obscureText: _obscurePassword,
                                style: TextStyle(fontSize: 17, color: label),
                                decoration: InputDecoration(
                                  hintText: 'New password',
                                  hintStyle: TextStyle(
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
                            IconButton(
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 20,
                                color: label2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorText!,
                  style: TextStyle(fontSize: 13, color: danger),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading
                      ? null
                      : (_codeSent ? _updatePassword : _sendCode),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBg,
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
                          _codeSent ? 'Update password' : 'Send code',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: primaryFg,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
