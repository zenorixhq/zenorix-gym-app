import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/membership/services/membership_service.dart';
import 'package:flutter/material.dart';

class FreezeMembershipModal extends StatefulWidget {
  const FreezeMembershipModal({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const FreezeMembershipModal(),
    );
  }

  @override
  State<FreezeMembershipModal> createState() => _FreezeMembershipModalState();
}

class _FreezeMembershipModalState extends State<FreezeMembershipModal> {
  int? _selectedPreset = 30; // 7, 14, 30, or null if custom
  bool _isCustom = false;
  late final TextEditingController _customController;
  String _selectedReason = 'Travel';
  bool _isLoading = false;

  final List<int> _presets = [7, 14, 30];
  final List<String> _reasons = ['Travel', 'Medical', 'Work', 'Personal'];

  @override
  void initState() {
    super.initState();
    _customController = TextEditingController(text: '45');
  }

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  int get _effectiveDays {
    if (_isCustom) {
      final parsed = int.tryParse(_customController.text.trim());
      return (parsed != null && parsed > 0) ? parsed : 1;
    }
    return _selectedPreset ?? 30;
  }

  Future<void> _confirmFreeze() async {
    final days = _effectiveDays;
    setState(() => _isLoading = true);

    await MembershipService.freezeMembership(
      days: days,
      reason: _selectedReason,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);
    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.pause_circle_filled, color: Color(0xFFFBBF24), size: 18),
            const SizedBox(width: 8),
            Text(
              'Membership paused for $days days',
              style: const TextStyle(
                fontFamily: 'ClashDisplay',
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF0F172A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final days = _effectiveDays;
    final projectedRenewal =
        MembershipService.renewalDate.add(Duration(days: days));
    final formattedRenewal = MembershipService.formatMonthDay(projectedRenewal);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppRadii.xxl),
          topRight: Radius.circular(AppRadii.xxl),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.xl + bottomInset,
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
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(AppRadii.full),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Minimal Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'PAUSE MEMBERSHIP',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'ClashDisplay',
                      letterSpacing: 0.5,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.lg),

              // Duration Label
              const Text('DURATION', style: AppTypography.sectionLabel),
              const SizedBox(height: AppSpacing.sm),

              // Duration Pills (7D, 14D, 30D, Custom)
              Row(
                children: [
                  ..._presets.map((d) {
                    final isSelected = !_isCustom && _selectedPreset == d;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.xs),
                        child: _buildChoiceChip(
                          label: '$d Days',
                          isSelected: isSelected,
                          onTap: () {
                            setState(() {
                              _isCustom = false;
                              _selectedPreset = d;
                            });
                          },
                        ),
                      ),
                    );
                  }),
                  Expanded(
                    child: _buildChoiceChip(
                      label: 'Custom',
                      isSelected: _isCustom,
                      onTap: () {
                        setState(() {
                          _isCustom = true;
                          _selectedPreset = null;
                        });
                      },
                    ),
                  ),
                ],
              ),

              // Custom Days Input (shown when Custom is active)
              if (_isCustom) ...[
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _customController,
                        keyboardType: TextInputType.number,
                        autofocus: true,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'ClashDisplay',
                          color: Color(0xFF7C3AED),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Enter days',
                          suffixText: 'days',
                          suffixStyle: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            borderSide: const BorderSide(
                              color: Color(0xFF7C3AED),
                              width: 1.5,
                            ),
                          ),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: AppSpacing.lg),

              // Reason Label
              const Text('REASON', style: AppTypography.sectionLabel),
              const SizedBox(height: AppSpacing.sm),

              // Reason Pills
              Row(
                children: _reasons.map((r) {
                  final isSelected = _selectedReason == r;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: _buildChoiceChip(
                        label: r,
                        isSelected: isSelected,
                        onTap: () => setState(() => _selectedReason = r),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Minimal Single-Line Summary
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Next Renewal:',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '$formattedRenewal (pushed by $days days)',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF7C3AED),
                        fontFamily: 'ClashDisplay',
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Minimal Action Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isLoading || days <= 0 ? null : _confirmFreeze,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED),
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                    ),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'Pause for $days Days',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'ClashDisplay',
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

  Widget _buildChoiceChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF7C3AED) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(
            color: isSelected ? const Color(0xFF7C3AED) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontFamily: 'ClashDisplay',
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? AppColors.white : const Color(0xFF334155),
          ),
        ),
      ),
    );
  }
}
