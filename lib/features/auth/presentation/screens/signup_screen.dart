import 'dart:async';
import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/core/constants/gym_branches.dart';
import 'package:fitnessapp/features/admin/services/admin_service.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/auth/services/onboarding_service.dart';
import 'package:fitnessapp/features/inbody/services/inbody_service.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/avatar_upload_modal.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:fitnessapp/shared/widgets/action_success_toast.dart';
import 'package:fitnessapp/shared/widgets/unit45_loading_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SignUpScreen extends StatefulWidget {
  final String? initialEmail;

  const SignUpScreen({super.key, this.initialEmail});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _idNumberController = TextEditingController();
  final _phoneController = TextEditingController();
  final _specializationController = TextEditingController();
  String _selectedGymBranch = GymBranches.vyttila;

  String _selectedRole = 'client'; // auto-detected from invited emails
  String _selectedIdType = 'Passport';
  String? _docFrontBase64;
  String? _selfieBase64;
  bool _enableKyc = false;
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _trainerDetected = false; // true when email matches admin invite list
  Timer? _coachCheckDebounce;

  final List<String> _idTypes = [
    'Passport',
    "Driver's License",
    'National ID',
    'Gym Member Card',
  ];

  @override
  void dispose() {
    _coachCheckDebounce?.cancel();
    _nameController.dispose();
    _emailController.removeListener(_onEmailChanged);
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _idNumberController.dispose();
    _phoneController.dispose();
    _specializationController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    ProfileImageService.avatarNotifier.value = ProfileImageService.defaultAvatar;
    ProfileImageService.coachAvatarNotifier.value =
        ProfileImageService.defaultCoachAvatar;
    _emailController.addListener(_onEmailChanged);
    final prefill = widget.initialEmail?.trim() ?? '';
    if (prefill.isNotEmpty) {
      _emailController.text = prefill;
      _onEmailChanged();
    }
  }

  /// Auto-detect trainer role when user types an invited trainer email
  void _onEmailChanged() {
    final email = _emailController.text.trim();
    final isLocalInvited = AdminService.isInvitedTrainerEmail(email);
    if (isLocalInvited != _trainerDetected) {
      setState(() {
        _trainerDetected = isLocalInvited;
        _selectedRole = isLocalInvited ? 'trainer' : 'client';
      });
    }

    _coachCheckDebounce?.cancel();
    if (!email.contains('@')) return;
    _coachCheckDebounce = Timer(const Duration(milliseconds: 350), () async {
      final isCloudInvited = await AuthService.checkIsInvitedCoach(email);
      if (!mounted || _emailController.text.trim() != email) return;
      final detected = isLocalInvited || isCloudInvited;
      if (detected != _trainerDetected) {
        setState(() {
          _trainerDetected = detected;
          _selectedRole = detected ? 'trainer' : 'client';
        });
      }
    });
  }

  Future<void> _pickKycDoc({bool fromCamera = false}) async {
    final image =
        await ProfileImageService.pickKycDocument(fromCamera: fromCamera);
    if (image != null && mounted) {
      setState(() => _docFrontBase64 = image);
    }
  }

  Future<void> _pickKycSelfie() async {
    final image =
        await ProfileImageService.pickKycDocument(fromCamera: true);
    if (image != null && mounted) {
      setState(() => _selfieBase64 = image);
    }
  }

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // AuthService.signUp auto-detects trainer role from invited emails
      final isInvitedCloud = await AuthService.checkIsInvitedCoach(
        _emailController.text,
      );
      final isTrainer = _selectedRole == 'trainer' || isInvitedCloud;
      if (!isTrainer && _phoneController.text.trim().isNotEmpty) {
        final existingHint = await AuthService.findExistingAccountByPhone(
          _phoneController.text.trim(),
        );
        if (existingHint != null && mounted) {
          setState(() => _isLoading = false);
          await showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Account Already Exists'),
              content: Text(
                'An account ($existingHint) is already registered with this phone number. Please sign in instead.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    context.go(AppRoutes.login);
                  },
                  child: const Text('Sign in instead'),
                ),
              ],
            ),
          );
          return;
        }
      }
      final response = await AuthService.signUp(
        email: _emailController.text,
        password: _passwordController.text,
        fullName: _nameController.text,
        role: _selectedRole,
        phone: _phoneController.text.trim().isNotEmpty
            ? _phoneController.text.trim()
            : null,
        gymBranch: _selectedGymBranch,
        specialization: isTrainer ? _specializationController.text.trim() : null,
        avatarUrl: isTrainer
            ? ProfileImageService.coachAvatarNotifier.value
            : ProfileImageService.avatarNotifier.value,
      );

      if (!mounted) return;

      if (response.user != null || response.session != null) {
        if (response.user != null) {
          await ProfileImageService.syncForCurrentUser(user: response.user);
        }

        if (!isTrainer && _phoneController.text.trim().isNotEmpty) {
          await InbodyService.claimOrPullForPhone(
            _phoneController.text.trim(),
            userId: response.user?.id,
          );
        }

        // Save KYC verification if enabled for member
        if (!isTrainer && _enableKyc && _idNumberController.text.trim().isNotEmpty) {
          await ProfileImageService.submitKycVerification(
            idType: _selectedIdType,
            idNumber: _idNumberController.text.trim(),
            docFrontBase64: _docFrontBase64,
            selfieBase64: _selfieBase64,
          );
        }

        await ActionSuccessToast.show(
          context: context,
          imageAsset: 'assets/images/toast/success_star_button.png',
          title: isTrainer ? 'Coach Account Created' : 'Account Created',
          message: isTrainer
              ? 'Welcome Coach ${_nameController.text.trim()} to Unit 45 Studio!'
              : (_enableKyc
                  ? 'Welcome to Unit 45! ID Verified for QR Gate Pass.'
                  : 'Welcome to Unit 45! Please sign in.'),
          badgeText: isTrainer ? 'COACH' : _nameController.text.trim(),
        );

        if (!mounted) return;
        if (isTrainer) {
          context.go(AppRoutes.coachStudio);
        } else if (!OnboardingService.profileNotifier.value.completed) {
          context.go(AppRoutes.onboarding);
        } else {
          context.go(AppRoutes.home);
        }
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      final code = e.code?.toLowerCase() ?? '';
      final rawMsg = e.message.toLowerCase();
      String friendlyMsg = e.message;
      if (code == 'user_already_exists' || rawMsg.contains('already registered')) {
        friendlyMsg = 'An account with this email already exists. Please sign in instead.';
      } else if (code == 'weak_password' || rawMsg.contains('password')) {
        friendlyMsg = 'Password is too weak. Use at least 6 characters.';
      } else if (code == 'invalid_credentials' || rawMsg.contains('invalid email')) {
        friendlyMsg = 'Please enter a valid email address.';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(friendlyMsg),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          action: (code == 'user_already_exists' ||
                  rawMsg.contains('already registered'))
              ? SnackBarAction(
                  label: 'Sign in',
                  textColor: Colors.white,
                  onPressed: () => context.go(AppRoutes.login),
                )
              : null,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registration failed: ${e.toString()}'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildAvatarImage(String source, {double size = 84}) {
    return ProfileImageService.buildAvatarWidget(
      source,
      size: size,
      fallback: ProfileImageService.buildMonogram45(size: size),
    );
  }

  Widget _groupedRow({
    required Widget child,
    double height = 52,
  }) {
    return SizedBox(height: height, child: child);
  }

  InputDecoration _cleanInputDecoration({
    required String hintText,
    required Color label2,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        fontFamily: 'Satoshi',
        fontSize: 16,
        color: label2,
      ),
      border: InputBorder.none,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      errorStyle: const TextStyle(height: 0.01, fontSize: 0),
    );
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
    final isTrainer = _selectedRole == 'trainer';

    return Scaffold(
      backgroundColor: bg,
      body: Unit45LoadingOverlay(
        isLoading: _isLoading,
        message: isTrainer
            ? 'REGISTERING UNIT 45 COACH'
            : 'CREATING YOUR UNIT 45 ACCOUNT',
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go(AppRoutes.login);
                            }
                          },
                          icon: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: label,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Centered Unit 45 Emblem (matching LoginScreen)
                      Center(
                        child: Image.asset(
                          isDark
                              ? 'assets/images/unit45_logo_transparent_white.png'
                              : 'assets/images/unit45_logo_transparent_dark.png',
                          height: 52,
                          fit: BoxFit.contain,
                        ),
                      ),

                      const SizedBox(height: 28),

                      Text(
                        isTrainer ? 'Coach registration' : 'Create account',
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
                        isTrainer
                            ? 'Create your verified Unit 45 trainer account'
                            : 'Join the Unit 45 gym community',
                        style: TextStyle(
                          fontFamily: 'Satoshi',
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          height: 20 / 15,
                          color: label2,
                        ),
                      ),

                      const SizedBox(height: 20),

                      if (_trainerDetected) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF251738)
                                : const Color(0xFFF3E8FF),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isTrainer
                                  ? const Color(0xFFD4B151)
                                  : accent,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              HugeIcon(
                                icon: HugeIcons.strokeRoundedCrown,
                                size: 20,
                                color: isTrainer
                                    ? const Color(0xFFD4B151)
                                    : accent,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Trainer Account Recognized',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: label,
                                        fontFamily: 'ClashDisplay',
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Admin pre-registered this email for coach onboarding.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: label2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      // Compact Avatar Picker
                      Center(
                        child: GestureDetector(
                          onTap: () => AvatarUploadModal.show(
                            context,
                            isCoach: isTrainer,
                          ),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              ValueListenableBuilder<String>(
                                valueListenable: isTrainer
                                    ? ProfileImageService.coachAvatarNotifier
                                    : ProfileImageService.avatarNotifier,
                                builder: (context, activeAvatar, _) {
                                  return Container(
                                    width: 72,
                                    height: 72,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isTrainer
                                            ? const Color(0xFFD4B151)
                                            : accent,
                                        width: 2,
                                      ),
                                    ),
                                    child: ClipOval(
                                      child: _buildAvatarImage(
                                        activeAvatar,
                                        size: 72,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              Positioned(
                                right: -2,
                                bottom: -2,
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: isTrainer
                                        ? const Color(0xFFD4B151)
                                        : accent,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: bg, width: 2),
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt_rounded,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Center(
                        child: Text(
                          isTrainer
                              ? 'Tap to upload coach photo'
                              : 'Tap to upload photo (optional)',
                          style: TextStyle(
                            fontFamily: 'Satoshi',
                            fontSize: 12,
                            color: label2,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Grouped Input Card matching LoginScreen
                      AutofillGroup(
                        child: Container(
                          decoration: BoxDecoration(
                            color: surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: separator, width: 0.5),
                          ),
                          child: Column(
                            children: [
                              _groupedRow(
                                child: TextFormField(
                                  controller: _nameController,
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.next,
                                  style: TextStyle(
                                    fontFamily: 'Satoshi',
                                    fontSize: 16,
                                    color: label,
                                  ),
                                  decoration: _cleanInputDecoration(
                                    hintText: 'Full name',
                                    label2: label2,
                                  ),
                                  validator: (value) =>
                                      (value == null || value.trim().isEmpty)
                                          ? 'Required'
                                          : null,
                                ),
                              ),
                              Divider(
                                height: 0.5,
                                thickness: 0.5,
                                color: separator,
                                indent: 16,
                              ),
                              _groupedRow(
                                child: TextFormField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const [AutofillHints.email],
                                  style: TextStyle(
                                    fontFamily: 'Satoshi',
                                    fontSize: 16,
                                    color: label,
                                  ),
                                  decoration: _cleanInputDecoration(
                                    hintText: 'Email',
                                    label2: label2,
                                  ),
                                  validator: (value) =>
                                      (value == null || !value.contains('@'))
                                          ? 'Invalid email'
                                          : null,
                                ),
                              ),
                              Divider(
                                height: 0.5,
                                thickness: 0.5,
                                color: separator,
                                indent: 16,
                              ),
                              _groupedRow(
                                child: TextFormField(
                                  controller: _phoneController,
                                  keyboardType: TextInputType.phone,
                                  textInputAction: TextInputAction.next,
                                  style: TextStyle(
                                    fontFamily: 'Satoshi',
                                    fontSize: 16,
                                    color: label,
                                  ),
                                  decoration: _cleanInputDecoration(
                                    hintText: 'Phone number (optional)',
                                    label2: label2,
                                  ),
                                ),
                              ),
                              Divider(
                                height: 0.5,
                                thickness: 0.5,
                                color: separator,
                                indent: 16,
                              ),
                              _groupedRow(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: _selectedGymBranch,
                                      isExpanded: true,
                                      dropdownColor: surface,
                                      style: TextStyle(
                                        fontFamily: 'Satoshi',
                                        fontSize: 16,
                                        color: label,
                                      ),
                                      items: GymBranches.all
                                          .map(
                                            (branch) => DropdownMenuItem(
                                              value: branch,
                                              child: Text(branch),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: (val) {
                                        if (val != null) {
                                          setState(
                                            () => _selectedGymBranch = val,
                                          );
                                        }
                                      },
                                    ),
                                  ),
                                ),
                              ),
                              if (isTrainer) ...[
                                Divider(
                                  height: 0.5,
                                  thickness: 0.5,
                                  color: separator,
                                  indent: 16,
                                ),
                                _groupedRow(
                                  child: TextFormField(
                                    controller: _specializationController,
                                    textInputAction: TextInputAction.next,
                                    style: TextStyle(
                                      fontFamily: 'Satoshi',
                                      fontSize: 16,
                                      color: label,
                                    ),
                                    decoration: _cleanInputDecoration(
                                      hintText:
                                          'Specialization (e.g. Strength, HIIT)',
                                      label2: label2,
                                    ),
                                  ),
                                ),
                              ],
                              Divider(
                                height: 0.5,
                                thickness: 0.5,
                                color: separator,
                                indent: 16,
                              ),
                              _groupedRow(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: _passwordController,
                                        obscureText: _obscurePassword,
                                        textInputAction: TextInputAction.next,
                                        autofillHints: const [
                                          AutofillHints.newPassword,
                                        ],
                                        style: TextStyle(
                                          fontFamily: 'Satoshi',
                                          fontSize: 16,
                                          color: label,
                                        ),
                                        decoration: _cleanInputDecoration(
                                          hintText: 'Password',
                                          label2: label2,
                                        ),
                                        validator: (value) =>
                                            (value == null || value.length < 6)
                                                ? 'Min 6 chars'
                                                : null,
                                      ),
                                    ),
                                    IconButton(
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
                                  ],
                                ),
                              ),
                              Divider(
                                height: 0.5,
                                thickness: 0.5,
                                color: separator,
                                indent: 16,
                              ),
                              _groupedRow(
                                child: TextFormField(
                                  controller: _confirmPasswordController,
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.done,
                                  style: TextStyle(
                                    fontFamily: 'Satoshi',
                                    fontSize: 16,
                                    color: label,
                                  ),
                                  decoration: _cleanInputDecoration(
                                    hintText: 'Confirm password',
                                    label2: label2,
                                  ),
                                  validator: (value) =>
                                      value != _passwordController.text
                                          ? 'Passwords do not match'
                                          : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      if (!isTrainer) ...[
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: separator, width: 0.5),
                          ),
                          child: SwitchListTile(
                            dense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 2,
                            ),
                            title: Text(
                              'Verify ID for QR Gate Pass',
                              style: TextStyle(
                                fontFamily: 'Satoshi',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: label,
                              ),
                            ),
                            subtitle: Text(
                              'Optional KYC verification',
                              style: TextStyle(
                                fontFamily: 'Satoshi',
                                fontSize: 12,
                                color: label2,
                              ),
                            ),
                            activeThumbColor: accent,
                            value: _enableKyc,
                            onChanged: (v) => setState(() => _enableKyc = v),
                          ),
                        ),
                        if (_enableKyc) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: separator, width: 0.5),
                            ),
                            child: Column(
                              children: [
                                DropdownButtonFormField<String>(
                                  initialValue: _selectedIdType,
                                  dropdownColor: surface,
                                  style: TextStyle(
                                    fontFamily: 'Satoshi',
                                    fontSize: 15,
                                    color: label,
                                  ),
                                  decoration: const InputDecoration(
                                    labelText: 'ID Type',
                                    isDense: true,
                                    border: OutlineInputBorder(),
                                  ),
                                  items: _idTypes
                                      .map(
                                        (t) => DropdownMenuItem(
                                          value: t,
                                          child: Text(t),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => _selectedIdType = v);
                                    }
                                  },
                                ),
                                const SizedBox(height: 10),
                                TextFormField(
                                  controller: _idNumberController,
                                  style: TextStyle(
                                    fontFamily: 'Satoshi',
                                    fontSize: 15,
                                    color: label,
                                  ),
                                  decoration: const InputDecoration(
                                    labelText: 'ID Number',
                                    isDense: true,
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            _pickKycDoc(fromCamera: false),
                                        icon: const Icon(
                                          Icons.upload_file_rounded,
                                          size: 16,
                                        ),
                                        label: Text(
                                          _docFrontBase64 != null
                                              ? 'ID Added'
                                              : 'Upload ID',
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: _pickKycSelfie,
                                        icon: const Icon(
                                          Icons.camera_alt_outlined,
                                          size: 16,
                                        ),
                                        label: Text(
                                          _selfieBase64 != null
                                              ? 'Selfie Added'
                                              : 'Take Selfie',
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],

                      const SizedBox(height: 20),

                      // Primary Submit Button matching LoginScreen
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleSignUp,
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
                                  isTrainer
                                      ? 'Register as coach'
                                      : 'Create account',
                                  style: TextStyle(
                                    fontFamily: 'Satoshi',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: primaryFg,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Switch to Login
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Already have an account? ',
                            style: TextStyle(
                              fontFamily: 'Satoshi',
                              fontSize: 14,
                              color: label2,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => context.go(AppRoutes.login),
                            child: Text(
                              'Sign in',
                              style: TextStyle(
                                fontFamily: 'Satoshi',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: accent,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton(
                          onPressed: _isLoading
                              ? null
                              : () async {
                                  setState(() => _isLoading = true);
                                  try {
                                    await AuthService.signInWithGoogle();
                                  } catch (e) {
                                    if (mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Google sign-in failed: $e',
                                          ),
                                        ),
                                      );
                                    }
                                  } finally {
                                    if (mounted) {
                                      setState(() => _isLoading = false);
                                    }
                                  }
                                },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: separator),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            'Continue with Google',
                            style: TextStyle(
                              fontFamily: 'Satoshi',
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: label,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
