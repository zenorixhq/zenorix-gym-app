import 'dart:convert';
import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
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
  const SignUpScreen({super.key});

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
  final _gymBranchController =
      TextEditingController(text: 'Unit45 Fitness Academy • Kochi');

  String _selectedRole = 'client'; // 'client' or 'trainer'
  String _selectedIdType = 'Passport';
  String? _docFrontBase64;
  String? _selfieBase64;
  bool _enableKyc = false;
  bool _obscurePassword = true;
  bool _isLoading = false;

  final List<String> _idTypes = [
    'Passport',
    "Driver's License",
    'National ID',
    'Gym Member Card',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _idNumberController.dispose();
    _phoneController.dispose();
    _specializationController.dispose();
    _gymBranchController.dispose();
    super.dispose();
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
      final isTrainer = _selectedRole == 'trainer';
      final response = await AuthService.signUp(
        email: _emailController.text,
        password: _passwordController.text,
        fullName: _nameController.text,
        role: _selectedRole,
        phone: _phoneController.text.trim().isNotEmpty
            ? _phoneController.text.trim()
            : null,
        gymBranch: _gymBranchController.text.trim().isNotEmpty
            ? _gymBranchController.text.trim()
            : 'Unit45 Fitness Academy • Kochi',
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
    if (source.startsWith('data:image')) {
      try {
        final commaIdx = source.indexOf(',');
        final base64Str =
            commaIdx != -1 ? source.substring(commaIdx + 1) : source;
        return Image.memory(
          base64Decode(base64Str),
          width: size,
          height: size,
          fit: BoxFit.cover,
        );
      } catch (_) {}
    }

    return Image.network(
      source,
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(
        width: size,
        height: size,
        color: const Color(0xFFF1F5F9),
        child: const Icon(Icons.person, color: Color(0xFF94A3B8)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
        ),
      ),
      body: Unit45LoadingOverlay(
        isLoading: _isLoading,
        message: _selectedRole == 'trainer'
            ? 'REGISTERING UNIT 45 COACH'
            : 'CREATING YOUR UNIT 45 ACCOUNT',
        child: SafeArea(
        top: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xxl,
              vertical: AppSpacing.md,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                      height: 24,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    _selectedRole == 'trainer'
                        ? 'Coach Registration'
                        : 'Create Account',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'ClashDisplay',
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _selectedRole == 'trainer'
                        ? 'Create your verified Unit 45 trainer credentials'
                        : 'Join the Unit 45 gym community',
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
                                    size: 16,
                                    color: _selectedRole == 'client'
                                        ? const Color(0xFF7A4DF2)
                                        : const Color(0xFF64748B),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Member',
                                    style: TextStyle(
                                      fontFamily: 'ClashDisplay',
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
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
                                    size: 16,
                                    color: _selectedRole == 'trainer'
                                        ? const Color(0xFFD4B151)
                                        : const Color(0xFF64748B),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Trainer / Coach',
                                    style: TextStyle(
                                      fontFamily: 'ClashDisplay',
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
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
                      ],
                    ),
                  ),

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
                      border: Border.all(color: Colors.black12, width: 0.5),
                    ),
                    child: TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                      decoration: const InputDecoration(
                        hintText: 'alex.morgan@unit45.com',
                        hintStyle: TextStyle(color: Colors.black26),
                        prefixIcon: HugeIcon(
                          icon: HugeIcons.strokeRoundedMail01,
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
                          return 'Please enter your email';
                        }
                        if (!value.contains('@')) {
                          return 'Please enter a valid email address';
                        }
                        return null;
                      },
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

                    const SizedBox(height: AppSpacing.lg),

                    // Gym Branch
                    const Text('ASSIGNED GYM BRANCH',
                        style: AppTypography.sectionLabel),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        border: Border.all(color: Colors.black12, width: 0.5),
                      ),
                      child: TextFormField(
                        controller: _gymBranchController,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                        decoration: const InputDecoration(
                          hintText: 'Unit45 Fitness Academy • Kochi',
                          hintStyle: TextStyle(color: Colors.black26),
                          prefixIcon: Icon(
                            Icons.fitness_center_rounded,
                            size: 20,
                            color: Color(0xFF7A4DF2),
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: 16,
                          ),
                        ),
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
