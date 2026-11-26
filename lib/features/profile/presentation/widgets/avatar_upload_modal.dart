import 'dart:convert';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/profile/presentation/screens/profile_photo_crop_screen.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';

class AvatarUploadModal extends StatefulWidget {
  final bool isCoach;
  final String? title;

  const AvatarUploadModal({
    super.key,
    this.isCoach = false,
    this.title,
  });

  static Future<void> show(
    BuildContext context, {
    bool isCoach = false,
    String? title,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AvatarUploadModal(
        isCoach: isCoach,
        title: title,
      ),
    );
  }

  @override
  State<AvatarUploadModal> createState() => _AvatarUploadModalState();
}

class _AvatarUploadModalState extends State<AvatarUploadModal> {
  late String _currentAvatar;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _currentAvatar = widget.isCoach
        ? ProfileImageService.coachAvatarNotifier.value
        : ProfileImageService.avatarNotifier.value;
  }

  Future<void> _handleCamera() async {
    setState(() => _isLoading = true);
    final bytes = await ProfileImageService.takePhotoBytesWithCamera();
    setState(() => _isLoading = false);

    if (!mounted || bytes == null) return;

    final cropped = await ProfilePhotoCropScreen.open(
      context,
      imageBytes: bytes,
      title: widget.isCoach ? 'Crop Coach Photo' : 'Crop Profile Photo',
      onSave: widget.isCoach
          ? (b64) => ProfileImageService.setCoachAvatar(b64)
          : (b64) => ProfileImageService.setAvatar(b64),
    );

    if (cropped == true && mounted) {
      setState(() => _currentAvatar = widget.isCoach
          ? ProfileImageService.coachAvatarNotifier.value
          : ProfileImageService.avatarNotifier.value);
      Navigator.of(context).pop();
    }
  }

  Future<void> _handleGallery() async {
    setState(() => _isLoading = true);
    final bytes = await ProfileImageService.pickImageBytesFromGallery();
    setState(() => _isLoading = false);

    if (!mounted || bytes == null) return;

    final cropped = await ProfilePhotoCropScreen.open(
      context,
      imageBytes: bytes,
      title: widget.isCoach ? 'Crop Coach Photo' : 'Crop Profile Photo',
      onSave: widget.isCoach
          ? (b64) => ProfileImageService.setCoachAvatar(b64)
          : (b64) => ProfileImageService.setAvatar(b64),
    );

    if (cropped == true && mounted) {
      setState(() => _currentAvatar = widget.isCoach
          ? ProfileImageService.coachAvatarNotifier.value
          : ProfileImageService.avatarNotifier.value);
      Navigator.of(context).pop();
    }
  }

  Future<void> _handleCropCurrent() async {
    setState(() => _isLoading = true);
    final bytes = await ProfileImageService.resolveImageBytes(_currentAvatar);
    setState(() => _isLoading = false);

    if (!mounted) return;

    if (bytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not load current image for cropping.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final cropped = await ProfilePhotoCropScreen.open(
      context,
      imageBytes: bytes,
      title: widget.isCoach ? 'Crop Coach Photo' : 'Crop Profile Photo',
      onSave: widget.isCoach
          ? (b64) => ProfileImageService.setCoachAvatar(b64)
          : (b64) => ProfileImageService.setAvatar(b64),
    );

    if (cropped == true && mounted) {
      setState(() => _currentAvatar = widget.isCoach
          ? ProfileImageService.coachAvatarNotifier.value
          : ProfileImageService.avatarNotifier.value);
      Navigator.of(context).pop();
    }
  }

  void _selectPreset(String url) {
    setState(() => _currentAvatar = url);
    if (widget.isCoach) {
      ProfileImageService.setCoachAvatar(url);
    } else {
      ProfileImageService.setAvatar(url);
    }
  }

  Widget _buildAvatarImage(String source, {double size = 88}) {
    if (source.startsWith('data:image')) {
      try {
        final commaIdx = source.indexOf(',');
        final base64Str = commaIdx != -1 ? source.substring(commaIdx + 1) : source;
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
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppRadii.xxl),
          topRight: Radius.circular(AppRadii.xxl),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(AppRadii.full),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.title ?? (widget.isCoach ? 'Coach Photo' : 'Profile Photo'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'ClashDisplay',
                      color: AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: AppColors.textMuted),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Active Avatar Showcase
              Center(
                child: Stack(
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF7C3AED),
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF7C3AED).withValues(alpha: 0.2),
                            blurRadius: 16,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: _buildAvatarImage(_currentAvatar, size: 96),
                      ),
                    ),
                    if (_isLoading)
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black.withValues(alpha: 0.5),
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Direct Crop / Adjust option for current photo
              Center(
                child: TextButton.icon(
                  onPressed: _isLoading ? null : _handleCropCurrent,
                  icon: const Icon(
                    Icons.crop_rotate_rounded,
                    size: 16,
                    color: Color(0xFF7C3AED),
                  ),
                  label: const Text(
                    'Crop & Adjust Photo',
                    style: TextStyle(
                      color: Color(0xFF7C3AED),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFFF3E8FF),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.full),
                      side: const BorderSide(
                        color: Color(0xFFDDD6FE),
                        width: 1,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Action Buttons: Camera / Gallery
              Row(
                children: [
                  Expanded(
                    child: _UploadOptionCard(
                      icon: Icons.camera_alt_rounded,
                      title: 'Take Photo',
                      subtitle: 'Use Camera',
                      onTap: _isLoading ? null : _handleCamera,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _UploadOptionCard(
                      icon: Icons.photo_library_rounded,
                      title: 'Upload Image',
                      subtitle: 'From Gallery',
                      onTap: _isLoading ? null : _handleGallery,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              // Presets Section
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  widget.isCoach ? 'OR CHOOSE A GYM COACH AVATAR' : 'OR CHOOSE A GYM AVATAR',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              SizedBox(
                height: 64,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: (widget.isCoach
                          ? ProfileImageService.coachAvatarPresets
                          : ProfileImageService.avatarPresets)
                      .length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final presets = widget.isCoach
                        ? ProfileImageService.coachAvatarPresets
                        : ProfileImageService.avatarPresets;
                    final preset = presets[index];
                    final isSelected = _currentAvatar == preset;

                    return GestureDetector(
                      onTap: () => _selectPreset(preset),
                      child: Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF7C3AED)
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: ClipOval(
                          child: _buildAvatarImage(preset, size: 64),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Save button
              ProActionButton(
                text: 'Save Photo',
                onTap: () {
                  if (widget.isCoach) {
                    ProfileImageService.setCoachAvatar(_currentAvatar);
                  } else {
                    ProfileImageService.setAvatar(_currentAvatar);
                  }
                  Navigator.of(context).pop();
                },
                fontSize: 15,
                radius: AppRadii.lg,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UploadOptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _UploadOptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFEDE9FE),
                borderRadius: BorderRadius.circular(AppRadii.md),
              ),
              child: Icon(icon, color: const Color(0xFF7C3AED), size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
