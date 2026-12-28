import 'dart:async';
import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/core/constants/gym_branches.dart';
import 'package:fitnessapp/features/admin/services/admin_service.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/auth/services/onboarding_service.dart';
import 'package:fitnessapp/features/inbody/services/inbody_service.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/avatar_upload_modal.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:fitnessapp/shared/widgets/action_success_toast.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: Unit45LoadingOverlay(
        isLoading: _isLoading,
        message: _selectedRole == 'trainer'
            ? 'REGISTERING UNIT 45 COACH'
            : 'CREATING YOUR UNIT 45 ACCOUNT',
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                children: [
                  // Minimal top bar matching Onboarding & Sign-In
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go(AppRoutes.login);
                            }
                          },
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Color(0xFF111111),
                            size: 20,
                          ),
                        ),
                        Image.asset(
                          'assets/images/unit45_logo_transparent_dark.png',
                          height: 28,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const SizedBox(),
                        ),
                        TextButton(
                          onPressed: () => context.go(AppRoutes.login),
                          child: const Text(
                            'Sign in',
                            style: TextStyle(
                              fontFamily: 'Satoshi',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF7C3AED),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Column(
                                children: [
                                  Text(
                                    _selectedRole == 'trainer'
                                        ? 'Coach Registration'
                                        : 'Create Account',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: 'ClashDisplay',
                                      color: Color(0xFF111111),
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _selectedRole == 'trainer'
                                        ? 'Create your verified Unit 45 trainer credentials'
                                        : 'Join the Unit 45 gym community',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Color(0xFF6E6E73),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                  // Auto-detected trainer banner
                  if (_trainerDetected) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF251738), Color(0xFF3A1F5E)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFD4B151), width: 1.2),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFD4B151).withValues(alpha: 0.15),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const HugeIcon(
                            icon: HugeIcons.strokeRoundedCrown,
                            size: 20,
                            color: Color(0xFFD4B151),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Trainer Account Recognized',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFFAF7EE),
                                    fontFamily: 'ClashDisplay',
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Admin pre-registered this email for coach onboarding.',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: const Color(0xFFFAF7EE).withValues(alpha: 0.7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Avatar Picker
                  Center(
                    child: GestureDetector(
                      onTap: () => AvatarUploadModal.show(
                        context,
                        isCoach: _selectedRole == 'trainer',
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          ValueListenableBuilder<String>(
                            valueListenable: _selectedRole == 'trainer'
                                ? ProfileImageService.coachAvatarNotifier
                                : ProfileImageService.avatarNotifier,
                            builder: (context, activeAvatar, _) {
                              return Container(
                                width: 84,
                                height: 84,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: _selectedRole == 'trainer'
                                        ? const Color(0xFFD4B151)
                                        : const Color(0xFF7C3AED),
                                    width: 2.5,
                                  ),
                                ),
                                child: ClipOval(
                                  child: _buildAvatarImage(activeAvatar),
                                ),
                              );
                            },
                          ),
                          Positioned(
                            right: -2,
                            bottom: -2,
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: _selectedRole == 'trainer'
                                    ? const Color(0xFFD4B151)
                                    : const Color(0xFF7C3AED),
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: Colors.white, width: 2),
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      _selectedRole == 'trainer'
                          ? 'Tap to upload coach photo'
                          : 'Tap to upload member photo',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Full Name
                  const Text('FULL NAME', style: AppTypography.sectionLabel),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      border: Border.all(color: Colors.black12, width: 0.5),
                    ),
                    child: TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                      decoration: const InputDecoration(
                        hintText: 'Alex Morgan',
                        hintStyle: TextStyle(color: Colors.black26),
                        prefixIcon: HugeIcon(
                          icon: HugeIcons.strokeRoundedUser,
                          size: 20,
                          color: AppColors.textMuted,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: 16,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your full name';
                        }
                        return null;
                      },
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Email
                  const Text('EMAIL', style: AppTypography.sectionLabel),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      border: Border.all(
                        color: _trainerDetected
                            ? const Color(0xFFD4B151)
                            : Colors.black12,
                        width: _trainerDetected ? 1.5 : 0.5,
                      ),
                    ),
                    child: TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                        hintText: 'alex.morgan@unit45.com',
                        hintStyle: const TextStyle(color: Colors.black26),
                        prefixIcon: const HugeIcon(
                          icon: HugeIcons.strokeRoundedMail01,
                          size: 20,
                          color: AppColors.textMuted,
                        ),
                        suffixIcon: _trainerDetected
                            ? const Padding(
                                padding: EdgeInsets.only(right: 12),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    HugeIcon(
                                      icon: HugeIcons.strokeRoundedCrown,
                                      size: 16,
                                      color: Color(0xFFD4B151),
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'COACH',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFFD4B151),
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : null,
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
                  const SizedBox(height: 4),
                  Text(
                    _trainerDetected
                        ? '✓ Verified trainer email detected. Welcome Coach!'
                        : 'Trainers: Use the email assigned by club admin to unlock coach setup.',
                    style: TextStyle(
                      fontSize: 11,
                      color: _trainerDetected
                          ? const Color(0xFF059669)
                          : const Color(0xFF94A3B8),
                      fontWeight:
                          _trainerDetected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Password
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
                          return 'Please enter a password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Confirm Password
                  const Text('CONFIRM PASSWORD', style: AppTypography.sectionLabel),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      border: Border.all(color: Colors.black12, width: 0.5),
                    ),
                    child: TextFormField(
                      controller: _confirmPasswordController,
                      obscureText: _obscurePassword,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                      decoration: const InputDecoration(
                        hintText: '••••••••',
                        hintStyle: TextStyle(color: Colors.black26),
                        prefixIcon: HugeIcon(
                          icon: HugeIcons.strokeRoundedLockPassword,
                          size: 20,
                          color: AppColors.textMuted,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: 16,
                        ),
                      ),
                      validator: (value) {
                        if (value != _passwordController.text) {
                          return 'Passwords do not match';
                        }
                        return null;
                      },
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Phone Number
                  const Text('PHONE NUMBER', style: AppTypography.sectionLabel),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      border: Border.all(color: Colors.black12, width: 0.5),
                    ),
                    child: TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                      decoration: const InputDecoration(
                        hintText: '+91 98765 43210',
                        hintStyle: TextStyle(color: Colors.black26),
                        prefixIcon: Icon(
                          Icons.phone_outlined,
                          size: 20,
                          color: AppColors.textMuted,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Select Gym Location / Branch Dropdown (Available for both members & trainers)
                  const Text('SELECT GYM LOCATION / BRANCH',
                      style: AppTypography.sectionLabel),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    height: 54,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      border: Border.all(color: Colors.black12, width: 0.5),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedGymBranch,
                        isExpanded: true,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Color(0xFF683AD1),
                        ),
                        items: GymBranches.all.map((branch) {
                          final isVyttila = branch == GymBranches.vyttila;
                          return DropdownMenuItem<String>(
                            value: branch,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.location_on_rounded,
                                  size: 18,
                                  color: isVyttila
                                      ? const Color(0xFF683AD1)
                                      : const Color(0xFFD4B151),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    branch,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedGymBranch = val);
                          }
                        },
                      ),
                    ),
                  ),

                  if (_selectedRole == 'trainer') ...[
                    const SizedBox(height: AppSpacing.lg),

                    // Trainer Specialization
                    const Text('COACHING SPECIALIZATION',
                        style: AppTypography.sectionLabel),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        border: Border.all(color: Colors.black12, width: 0.5),
                      ),
                      child: TextFormField(
                        controller: _specializationController,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                        decoration: const InputDecoration(
                          hintText: 'e.g. Strength, Mobility & HIIT',
                          hintStyle: TextStyle(color: Colors.black26),
                          prefixIcon: Icon(
                            Icons.stars_rounded,
                            size: 20,
                            color: Color(0xFFD4B151),
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: 16,
                          ),
                        ),
                        validator: (v) {
                          if (_selectedRole == 'trainer' &&
                              (v == null || v.trim().isEmpty)) {
                            return 'Please enter your coaching specialization';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],

                  if (_selectedRole == 'client') ...[
                    const SizedBox(height: AppSpacing.lg),

                    // Optional ID & KYC Verification Section
                    Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: _enableKyc ? const Color(0xFFF5F3FF) : Colors.white,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      border: Border.all(
                        color: _enableKyc
                            ? const Color(0xFFC4B5FD)
                            : Colors.black12,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _enableKyc
                                  ? Icons.verified_user_rounded
                                  : Icons.shield_outlined,
                              color: _enableKyc
                                  ? const Color(0xFF7C3AED)
                                  : const Color(0xFF64748B),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Verify Identity for QR Gate Pass',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Switch(
                              value: _enableKyc,
                              activeColor: const Color(0xFF7C3AED),
                              onChanged: (val) =>
                                  setState(() => _enableKyc = val),
                            ),
                          ],
                        ),
                        if (_enableKyc) ...[
                          const SizedBox(height: 12),
                          const Text(
                            'DOCUMENT TYPE',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            children: _idTypes.map((type) {
                              final isSelected = _selectedIdType == type;
                              return ChoiceChip(
                                label: Text(type),
                                selected: isSelected,
                                onSelected: (selected) {
                                  if (selected) {
                                    setState(() => _selectedIdType = type);
                                  }
                                },
                                selectedColor: const Color(0xFF7C3AED),
                                labelStyle: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF475569),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 11,
                                ),
                                backgroundColor: const Color(0xFFF1F5F9),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius:
                                  BorderRadius.circular(AppRadii.sm),
                              border: Border.all(
                                  color: const Color(0xFFCBD5E1)),
                            ),
                            child: TextField(
                              controller: _idNumberController,
                              style: const TextStyle(fontSize: 13),
                              decoration: const InputDecoration(
                                hintText: 'ID / Passport Number',
                                hintStyle: TextStyle(
                                    color: Colors.black26, fontSize: 12),
                                prefixIcon: Icon(Icons.numbers,
                                    size: 16, color: Color(0xFF94A3B8)),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 10,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => _pickKycDoc(),
                                  icon: Icon(
                                    _docFrontBase64 != null
                                        ? Icons.check_circle
                                        : Icons.upload_file,
                                    size: 16,
                                    color: _docFrontBase64 != null
                                        ? const Color(0xFF059669)
                                        : const Color(0xFF7C3AED),
                                  ),
                                  label: Text(
                                    _docFrontBase64 != null
                                        ? 'ID Attached ✓'
                                        : 'Upload ID Doc',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: _docFrontBase64 != null
                                          ? const Color(0xFF059669)
                                          : const Color(0xFF7C3AED),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _pickKycSelfie,
                                  icon: Icon(
                                    _selfieBase64 != null
                                        ? Icons.check_circle
                                        : Icons.face,
                                    size: 16,
                                    color: _selfieBase64 != null
                                        ? const Color(0xFF059669)
                                        : const Color(0xFF7C3AED),
                                  ),
                                  label: Text(
                                    _selfieBase64 != null
                                        ? 'Face Photo ✓'
                                        : 'Take Selfie',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: _selfieBase64 != null
                                          ? const Color(0xFF059669)
                                          : const Color(0xFF7C3AED),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  ],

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
                            text: _selectedRole == 'trainer'
                                ? 'Register as Unit 45 Coach'
                                : 'Create Account',
                            fontSize: 16,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            onTap: _handleSignUp,
                          ),
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // Switch to Login
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account? ',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          context.pop();
                        },
                        child: const Text(
                          'Sign In',
                          style: TextStyle(
                            color: Color(0xFF9132DB),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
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
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Google sign-in failed: $e'),
                                    ),
                                  );
                                }
                              } finally {
                                if (mounted) setState(() => _isLoading = false);
                              }
                            },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFE5E5EA)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Continue with Google',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: _isLoading
                            ? null
                            : () async {
                                setState(() => _isLoading = true);
                                try {
                                  await AuthService.signIn(
                                    email: 'coach@unit45.com',
                                    password: 'Password123',
                                  );
                                  if (mounted) context.go(AppRoutes.coachStudio);
                                } catch (e) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Coach login failed: $e')),
                                    );
                                  }
                                } finally {
                                  if (mounted) setState(() => _isLoading = false);
                                }
                              },
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, 30),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Coach Login',
                          style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                        ),
                      ),
                      const Text('·', style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                      TextButton(
                        onPressed: _isLoading
                            ? null
                            : () async {
                                setState(() => _isLoading = true);
                                try {
                                  await AuthService.signIn(
                                    email: 'admin@unit45.com',
                                    password: 'Password123',
                                  );
                                  if (mounted) context.go(AppRoutes.adminPanel);
                                } catch (e) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Admin login failed: $e')),
                                    );
                                  }
                                } finally {
                                  if (mounted) setState(() => _isLoading = false);
                                }
                              },
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, 30),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Admin Login',
                          style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                        ),
                      ),
                    ],
                  ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  ),
),
    );
  }
}
