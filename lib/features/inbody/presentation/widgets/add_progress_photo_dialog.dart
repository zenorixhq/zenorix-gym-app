import 'dart:convert';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/inbody/models/progress_photo_record.dart';
import 'package:fitnessapp/features/inbody/services/progress_photo_service.dart';
import 'package:fitnessapp/shared/widgets/action_success_toast.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';

class AddProgressPhotoDialog extends StatefulWidget {
  const AddProgressPhotoDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddProgressPhotoDialog(),
    );
  }

  @override
  State<AddProgressPhotoDialog> createState() =>
      _AddProgressPhotoDialogState();
}

class _AddProgressPhotoDialogState extends State<AddProgressPhotoDialog> {
  final _weightController = TextEditingController(text: '78.5');
  final _bodyFatController = TextEditingController(text: '15.0');
  final _notesController = TextEditingController();

  String? _imageBase64;
  String _selectedPose = 'Front';
  bool _setAsAfter = true;
  bool _setAsBefore = false;
  bool _isSaving = false;

  final List<String> _poses = ['Front', 'Side', 'Back'];

  @override
  void dispose() {
    _weightController.dispose();
    _bodyFatController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto({bool fromCamera = true}) async {
    final image = await ProgressPhotoService.pickImage(fromCamera: fromCamera);
    if (image != null && mounted) {
      setState(() => _imageBase64 = image);
    }
  }

  Future<void> _handleSave() async {
    if (_imageBase64 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please take or upload a progress photo.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final weight = double.tryParse(_weightController.text) ?? 75.0;
    final bf = double.tryParse(_bodyFatController.text);

    setState(() => _isSaving = true);

    final record = ProgressPhotoRecord(
      id: 'photo_${DateTime.now().millisecondsSinceEpoch}',
      date: DateTime.now(),
      imageUrl: _imageBase64!,
      weightKg: weight,
      bodyFatPercentage: bf,
      pose: _selectedPose,
      notes: _notesController.text.trim(),
      isBefore: _setAsBefore,
      isAfter: _setAsAfter,
    );

    await ProgressPhotoService.addPhoto(record);

    if (!mounted) return;
    setState(() => _isSaving = false);
    Navigator.of(context).pop();

    ActionSuccessToast.show(
      context: context,
      imageAsset: 'assets/images/toast/success_star_button.png',
      title: 'Photo Vault Updated',
      message: 'New progress photo saved to your private encrypted vault.',
      badgeText: '$weight kg · $_selectedPose Pose',
    );
  }

  Widget _buildImagePreview() {
    if (_imageBase64 == null) return const SizedBox.shrink();

    try {
      final commaIdx = _imageBase64!.indexOf(',');
      final raw = commaIdx != -1 ? _imageBase64!.substring(commaIdx + 1) : _imageBase64!;
      return Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.lg),
            child: Image.memory(
              base64Decode(raw),
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: () => setState(() => _imageBase64 = null),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black54,
                ),
                child: const Icon(Icons.close, color: Colors.white, size: 18),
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
              // Drag handle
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

              // Title row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.lock_rounded, color: Color(0xFF7C3AED), size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Add Progress Photo',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'ClashDisplay',
                          color: AppColors.textPrimary,
                        ),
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

              // Photo Picker or Preview
              if (_imageBase64 != null)
                _buildImagePreview()
              else
                Row(
                  children: [
                    Expanded(
                      child: _PhotoPickerOption(
                        icon: Icons.camera_alt_rounded,
                        label: 'Take Photo',
                        onTap: () => _pickPhoto(fromCamera: true),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _PhotoPickerOption(
                        icon: Icons.photo_library_rounded,
                        label: 'From Gallery',
                        onTap: () => _pickPhoto(fromCamera: false),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: AppSpacing.lg),

              // Pose selection chips
              const Text(
                'POSE ANGLE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 8),

              Row(
                children: _poses.map((pose) {
                  final isSelected = _selectedPose == pose;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(pose),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) setState(() => _selectedPose = pose);
                      },
                      selectedColor: const Color(0xFF7C3AED),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : const Color(0xFF475569),
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                      backgroundColor: const Color(0xFFF1F5F9),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Weight & Body Fat Inputs
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'WEIGHT (KG)',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            border: Border.all(color: const Color(0xFFCBD5E1)),
                          ),
                          child: TextField(
                            controller: _weightController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                            decoration: const InputDecoration(
                              hintText: '78.5',
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'BODY FAT % (OPTIONAL)',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            border: Border.all(color: const Color(0xFFCBD5E1)),
                          ),
                          child: TextField(
                            controller: _bodyFatController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                            decoration: const InputDecoration(
                              hintText: '15.0',
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Before / After Toggles
              Row(
                children: [
                  Expanded(
                    child: CheckboxListTile(
                      value: _setAsAfter,
                      onChanged: (val) {
                        setState(() {
                          _setAsAfter = val ?? false;
                          if (_setAsAfter) _setAsBefore = false;
                        });
                      },
                      title: const Text('Set as After', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      contentPadding: EdgeInsets.zero,
                      activeColor: const Color(0xFF059669),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  ),
                  Expanded(
                    child: CheckboxListTile(
                      value: _setAsBefore,
                      onChanged: (val) {
                        setState(() {
                          _setAsBefore = val ?? false;
                          if (_setAsBefore) _setAsAfter = false;
                        });
                      },
                      title: const Text('Set as Before', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      contentPadding: EdgeInsets.zero,
                      activeColor: const Color(0xFF7C3AED),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Save button
              ProActionButton(
                text: _isSaving ? 'Encrypting & Saving...' : 'Save to Vault',
                onTap: _isSaving ? () {} : _handleSave,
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

class _PhotoPickerOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PhotoPickerOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(color: const Color(0xFFCBD5E1)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEDE9FE),
                borderRadius: BorderRadius.circular(AppRadii.full),
              ),
              child: Icon(icon, color: const Color(0xFF7C3AED), size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
