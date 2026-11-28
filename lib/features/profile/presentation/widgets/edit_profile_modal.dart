import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/core/constants/gym_branches.dart';
import 'package:fitnessapp/features/profile/services/user_profile_service.dart';
import 'package:fitnessapp/shared/widgets/action_success_toast.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';

class EditProfileModal extends StatefulWidget {
  final bool isTrainer;

  const EditProfileModal({super.key, this.isTrainer = false});

  static Future<void> show(BuildContext context, {bool isTrainer = false}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => EditProfileModal(isTrainer: isTrainer),
    );
  }

  @override
  State<EditProfileModal> createState() => _EditProfileModalState();
}

class _EditProfileModalState extends State<EditProfileModal> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late String _selectedGymBranch;
  late TextEditingController _emergencyContactController;
  late TextEditingController _specializationController;
  late TextEditingController _bioController;
  late TextEditingController _heightController;
  late TextEditingController _weightController;

  late String _selectedFitnessGoal;
  bool _isSaving = false;

  final List<String> _fitnessGoals = [
    'Hypertrophy & Strength',
    'Fat Loss & Conditioning',
    'Athletic Performance',
    'Mobility & Longevity',
  ];

  final List<String> _specializationChips = [
    'Strength',
    'Conditioning',
    'Mobility',
    'HIIT',
    '1-on-1 PT',
  ];

  @override
  void initState() {
    super.initState();
    final profile = UserProfileService.currentProfile;

    _nameController = TextEditingController(text: profile.fullName);
    _phoneController = TextEditingController(text: profile.phone);
    _addressController = TextEditingController(text: profile.address);
    _selectedGymBranch = GymBranches.normalize(profile.gymBranch);
    _emergencyContactController =
        TextEditingController(text: profile.emergencyContact ?? '');
    _specializationController =
        TextEditingController(text: profile.specialization ?? 'Strength, Mobility & Group Conditioning');
    _bioController = TextEditingController(text: profile.bio ?? '');
    _heightController = TextEditingController(text: profile.height ?? '178 cm');
    _weightController = TextEditingController(text: profile.weight ?? '74.5 kg');

    _selectedFitnessGoal = profile.fitnessGoal ?? _fitnessGoals.first;
    if (!_fitnessGoals.contains(_selectedFitnessGoal)) {
      _fitnessGoals.insert(0, _selectedFitnessGoal);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _emergencyContactController.dispose();
    _specializationController.dispose();
    _bioController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      await UserProfileService.updateProfile(
        fullName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        gymBranch: _selectedGymBranch,
        emergencyContact: widget.isTrainer
            ? null
            : _emergencyContactController.text.trim(),
        fitnessGoal: widget.isTrainer ? null : _selectedFitnessGoal,
        specialization: widget.isTrainer
            ? _specializationController.text.trim()
            : null,
        bio: widget.isTrainer ? _bioController.text.trim() : null,
        height: widget.isTrainer ? null : _heightController.text.trim(),
        weight: widget.isTrainer ? null : _weightController.text.trim(),
      );

      if (!mounted) return;
      Navigator.pop(context);

      await ActionSuccessToast.show(
        context: context,
        imageAsset: 'assets/images/toast/success_star_button.png',
        title: 'Profile Updated',
        message: 'Your personal information & gym details have been updated.',
        badgeText: _nameController.text.trim(),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update profile: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    String? hintText,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            fontFamily: 'ClashDisplay',
            color: Color(0xFF334155),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              fontFamily: 'Satoshi',
              color: Color(0xFF0F172A),
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: const TextStyle(
                fontSize: 13,
                color: Color(0xFF94A3B8),
                fontFamily: 'Satoshi',
              ),
              prefixIcon: Icon(
                icon,
                size: 20,
                color: const Color(0xFF7A4DF2),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 13,
              ),
            ),
            validator: validator ??
                (value) {
                  if (value == null || value.trim().isEmpty) {
                    return '$label is required';
                  }
                  return null;
                },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.90,
      ),
      padding: EdgeInsets.only(
        top: AppSpacing.md,
        left: AppSpacing.xl,
        right: AppSpacing.xl,
        bottom: bottomInset + AppSpacing.xl,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xxl)),
      ),
      child: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag Handle
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(AppRadii.full),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Title Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3E8FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          widget.isTrainer
                              ? Icons.workspace_premium_rounded
                              : Icons.edit_note_rounded,
                          color: const Color(0xFF7A4DF2),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.isTrainer ? 'Edit Coach Profile' : 'Edit Profile',
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'ClashDisplay',
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          Text(
                            widget.isTrainer
                                ? 'Update coaching info & gym branch'
                                : 'Update personal info & gym details',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                              fontFamily: 'Satoshi',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, size: 22),
                    color: const Color(0xFF64748B),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Form Scrollable Area
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Full Name
                      _buildField(
                        label: 'Full Name',
                        controller: _nameController,
                        icon: Icons.person_outline_rounded,
                        hintText: 'e.g. Anagh Sanil or Georgia Miller',
                      ),
                      const SizedBox(height: 14),

                      // Phone Number
                      _buildField(
                        label: 'Phone Number',
                        controller: _phoneController,
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        hintText: 'e.g. +91 98765 43210',
                      ),
                      const SizedBox(height: 14),

                      // Address / City
                      _buildField(
                        label: 'Residential Address / City',
                        controller: _addressController,
                        icon: Icons.location_on_outlined,
                        hintText: 'e.g. Marine Drive, Kochi, Kerala 682031',
                      ),
                      const SizedBox(height: 14),

                      // Gym Branch Dropdown
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Assigned Gym Branch',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'ClashDisplay',
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            height: 48,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedGymBranch,
                                isExpanded: true,
                                icon: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: Color(0xFF683AD1),
                                ),
                                items: GymBranches.all.map((b) {
                                  final isVyttila = b == GymBranches.vyttila;
                                  return DropdownMenuItem(
                                    value: b,
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.location_on_rounded,
                                          size: 16,
                                          color: isVyttila
                                              ? const Color(0xFF683AD1)
                                              : const Color(0xFFD4B151),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            b,
                                            style: const TextStyle(
                                              fontSize: 13,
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
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Role-Specific Section
                      if (widget.isTrainer) ...[
                        const Text(
                          'COACHING CREDENTIALS',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'ClashDisplay',
                            letterSpacing: 1.2,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Specialization Quick Chips
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: _specializationChips.map((chip) {
                            final isContained = _specializationController.text
                                .toLowerCase()
                                .contains(chip.toLowerCase());
                            return FilterChip(
                              label: Text(chip),
                              selected: isContained,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Satoshi',
                                color: isContained
                                    ? Colors.white
                                    : const Color(0xFF475569),
                              ),
                              backgroundColor: Colors.white,
                              selectedColor: const Color(0xFF7A4DF2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: BorderSide(
                                  color: isContained
                                      ? const Color(0xFF7A4DF2)
                                      : const Color(0xFFE2E8F0),
                                ),
                              ),
                              onSelected: (selected) {
                                final current = _specializationController.text;
                                if (selected && !isContained) {
                                  _specializationController.text = current.isEmpty
                                      ? chip
                                      : '$current, $chip';
                                } else if (!selected && isContained) {
                                  final parts = current
                                      .split(',')
                                      .map((s) => s.trim())
                                      .where((s) => s.toLowerCase() != chip.toLowerCase())
                                      .toList();
                                  _specializationController.text = parts.join(', ');
                                }
                                setState(() {});
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 10),

                        _buildField(
                          label: 'Disciplines & Focus Areas',
                          controller: _specializationController,
                          icon: Icons.stars_rounded,
                          hintText: 'e.g. Strength, Mobility & Group Conditioning',
                        ),
                        const SizedBox(height: 14),

                        _buildField(
                          label: 'Coach Bio & Philosophy',
                          controller: _bioController,
                          icon: Icons.description_outlined,
                          maxLines: 3,
                          validator: (_) => null,
                          hintText: 'Brief summary of your training ethos and certifications...',
                        ),
                      ] else ...[
                        const Text(
                          'GYM MEMBER PREFERENCES',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'ClashDisplay',
                            letterSpacing: 1.2,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Emergency Contact
                        _buildField(
                          label: 'Emergency Contact',
                          controller: _emergencyContactController,
                          icon: Icons.contact_emergency_outlined,
                          hintText: 'e.g. +91 98765 01234 (Guardian / Contact)',
                        ),
                        const SizedBox(height: 14),

                        // Fitness Goal selector
                        const Text(
                          'Primary Fitness Goal',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'ClashDisplay',
                            color: Color(0xFF334155),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: _fitnessGoals.map((goal) {
                            final isSelected = _selectedFitnessGoal == goal;
                            return ChoiceChip(
                              label: Text(goal),
                              selected: isSelected,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Satoshi',
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF475569),
                              ),
                              backgroundColor: Colors.white,
                              selectedColor: const Color(0xFF7A4DF2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: BorderSide(
                                  color: isSelected
                                      ? const Color(0xFF7A4DF2)
                                      : const Color(0xFFE2E8F0),
                                ),
                              ),
                              onSelected: (_) {
                                setState(() => _selectedFitnessGoal = goal);
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),

                        // Height & Weight
                        Row(
                          children: [
                            Expanded(
                              child: _buildField(
                                label: 'Height',
                                controller: _heightController,
                                icon: Icons.height_rounded,
                                hintText: '178 cm',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildField(
                                label: 'Target Weight',
                                controller: _weightController,
                                icon: Icons.monitor_weight_outlined,
                                hintText: '74.5 kg',
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Action Buttons
              ProActionButton(
                text: _isSaving ? 'Saving Changes...' : 'Save Profile',
                fontSize: 15,
                padding: const EdgeInsets.symmetric(vertical: 15),
                onTap: () {
                  if (!_isSaving) {
                    _handleSave();
                  }
                },
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Cancel',
                  style: TextStyle(
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Satoshi',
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
