import 'dart:convert';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:fitnessapp/shared/widgets/action_success_toast.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';

class KycVerificationModal extends StatefulWidget {
  const KycVerificationModal({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const KycVerificationModal(),
    );
  }

  @override
  State<KycVerificationModal> createState() => _KycVerificationModalState();
}

class _KycVerificationModalState extends State<KycVerificationModal> {
  final _idNumberController = TextEditingController();
  String _selectedIdType = 'Passport';
  String? _docFrontBase64;
  String? _selfieBase64;
  bool _isSubmitting = false;

  final List<String> _idTypes = [
    'Passport',
    "Driver's License",
    'National ID',
    'Gym Member Card',
  ];

  @override
  void initState() {
    super.initState();
    _selectedIdType = ProfileImageService.kycIdTypeNotifier.value;
    _idNumberController.text = ProfileImageService.kycIdNumberNotifier.value;
    _docFrontBase64 = ProfileImageService.kycDocFrontNotifier.value;
    _selfieBase64 = ProfileImageService.kycSelfieNotifier.value;
  }

  @override
  void dispose() {
    _idNumberController.dispose();
    super.dispose();
  }

  Future<void> _pickDocument({bool fromCamera = false}) async {
    final image =
        await ProfileImageService.pickKycDocument(fromCamera: fromCamera);
    if (image != null && mounted) {
      setState(() => _docFrontBase64 = image);
    }
  }

  Future<void> _pickSelfie() async {
    final image =
        await ProfileImageService.pickKycDocument(fromCamera: true);
    if (image != null && mounted) {
      setState(() => _selfieBase64 = image);
    }
  }

  Future<void> _handleSubmit() async {
    if (_idNumberController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your ID document number.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final success = await ProfileImageService.submitKycVerification(
      idType: _selectedIdType,
      idNumber: _idNumberController.text.trim(),
      docFrontBase64: _docFrontBase64,
      selfieBase64: _selfieBase64,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (success) {
      Navigator.of(context).pop();
      ActionSuccessToast.show(
        context: context,
        imageAsset: 'assets/images/toast/success_star_button.png',
        title: 'ID Verified!',
        message: 'Your Unit 45 gym membership identity has been verified.',
        badgeText: 'KYC VERIFIED ✓',
      );
    }
  }

  Widget _buildThumbnail(String? base64Str, {required VoidCallback onClear}) {
    if (base64Str == null) return const SizedBox.shrink();

    try {
      final commaIdx = base64Str.indexOf(',');
      final raw = commaIdx != -1 ? base64Str.substring(commaIdx + 1) : base64Str;
      return Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.md),
            child: Image.memory(
              base64Decode(raw),
              width: double.infinity,
              height: 120,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 6,
            right: 6,
            child: GestureDetector(
              onTap: onClear,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black54,
                ),
                child: const Icon(Icons.close, color: Colors.white, size: 16),
              ),
            ),
          ),
        ],
      );
    } catch (_) {
      return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAlreadyVerified = ProfileImageService.kycVerifiedNotifier.value;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppRadii.xxl),
          topRight: Radius.circular(AppRadii.xxl),
        ),
      ),
      padding: EdgeInsets.only(
        left: AppSpacing.xl,
        right: AppSpacing.xl,
        top: AppSpacing.lg,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(AppRadii.full),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isAlreadyVerified
                              ? const Color(0xFFECFDF5)
                              : const Color(0xFFEDE9FE),
                          borderRadius: BorderRadius.circular(AppRadii.md),
                        ),
                        child: Icon(
                          isAlreadyVerified
                              ? Icons.verified_user_rounded
                              : Icons.badge_rounded,
                          color: isAlreadyVerified
                              ? const Color(0xFF059669)
                              : const Color(0xFF7C3AED),
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ID & Photo Verification',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'ClashDisplay',
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            isAlreadyVerified
                                ? 'Status: Verified Member ✓'
                                : 'Required for Gate Check-in',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isAlreadyVerified
                                  ? const Color(0xFF059669)
                                  : const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ],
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

              if (isAlreadyVerified) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    border: Border.all(color: const Color(0xFFA7F3D0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_rounded,
                          color: Color(0xFF059669), size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Identity Verified',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF065F46),
                              ),
                            ),
                            Text(
                              'Document: $_selectedIdType (${_idNumberController.text})',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF047857),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],

              // ID Document Type Selector
              const Text(
                'DOCUMENT TYPE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 8),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _idTypes.map((type) {
                  final isSelected = _selectedIdType == type;
                  return ChoiceChip(
                    label: Text(type),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) setState(() => _selectedIdType = type);
                    },
                    selectedColor: const Color(0xFF7C3AED),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : const Color(0xFF475569),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    backgroundColor: const Color(0xFFF1F5F9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.full),
                      side: BorderSide(
                        color: isSelected
                            ? const Color(0xFF7C3AED)
                            : const Color(0xFFE2E8F0),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.lg),

              // ID Number Input
              const Text(
                'DOCUMENT NUMBER',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 8),

              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: TextField(
                  controller: _idNumberController,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'e.g. A92837418 or DL-83921',
                    hintStyle: TextStyle(color: Colors.black26, fontSize: 13),
                    prefixIcon: Icon(Icons.numbers,
                        size: 20, color: Color(0xFF94A3B8)),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Upload ID Photo Front
              const Text(
                'ID CARD / PASSPORT PHOTO',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 8),

              if (_docFrontBase64 != null)
                _buildThumbnail(
                  _docFrontBase64,
                  onClear: () => setState(() => _docFrontBase64 = null),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: _UploadKycSlot(
                        icon: Icons.camera_alt_outlined,
                        label: 'Take Photo',
                        onTap: () => _pickDocument(fromCamera: true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _UploadKycSlot(
                        icon: Icons.upload_file_rounded,
                        label: 'Upload File',
                        onTap: () => _pickDocument(fromCamera: false),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: AppSpacing.lg),

              // Facial Recognition Selfie Photo
              const Text(
                'FACIAL PHOTO (FOR GATE TURNSTILE)',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 8),

              if (_selfieBase64 != null)
                _buildThumbnail(
                  _selfieBase64,
                  onClear: () => setState(() => _selfieBase64 = null),
                )
              else
                _UploadKycSlot(
                  icon: Icons.face_rounded,
                  label: 'Capture Selfie / Face Photo',
                  onTap: _pickSelfie,
                ),
              const SizedBox(height: AppSpacing.xl),

              // Submit Button
              ProActionButton(
                text: _isSubmitting
                    ? 'Verifying...'
                    : (isAlreadyVerified ? 'Update Verification' : 'Verify Identity'),
                onTap: _isSubmitting ? () {} : _handleSubmit,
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

class _UploadKycSlot extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _UploadKycSlot({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(
            color: const Color(0xFFCBD5E1),
            style: BorderStyle.solid,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFF7C3AED), size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF475569),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
