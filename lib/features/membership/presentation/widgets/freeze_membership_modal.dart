import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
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
  int _selectedDays = 30;
  String _selectedReason = '🏖️ Travel / Holiday';
  bool _isLoading = false;

  final List<int> _durations = [7, 14, 30, 60];
  final List<String> _reasons = [
    '🏖️ Travel / Holiday',
    '🩹 Injury / Recovery',
    '💼 Work / Exams',
    '🧘 Personal Break',
  ];

  Future<void> _confirmFreeze() async {
    setState(() => _isLoading = true);

    await MembershipService.freezeMembership(
      days: _selectedDays,
      reason: _selectedReason,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);
    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.pause_circle_filled, color: Color(0xFFFBBF24), size: 20),
            const SizedBox(width: 8),
            Text(
              'Membership paused for $_selectedDays days',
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
    final projectedRenewal =
        MembershipService.renewalDate.add(Duration(days: _selectedDays));
    final formattedRenewal = MembershipService.formatMonthDay(projectedRenewal);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppRadii.xxl),
          topRight: Radius.circular(AppRadii.xxl),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.lg,
      ),
      child: SafeArea(
        top: false,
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
            const SizedBox(height: AppSpacing.lg),

            // Header
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(AppRadii.md),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.pause_circle_outline,
                      color: Color(0xFFB45309),
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PAUSE MEMBERSHIP',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'ClashDisplay',
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        'Keep your days saved while you are away',
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, size: 22, color: Colors.grey),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.lg),

            // Duration selector
            const Text(
              'Select Pause Duration',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: _durations.map((days) {
                final isSelected = _selectedDays == days;
                return ChoiceChip(
                  label: Text(
                    days == 30 ? '30 Days (Recommended)' : '$days Days',
                    style: TextStyle(
                      fontSize: 12,
                      fontFamily: 'ClashDisplay',
                      fontWeight: FontWeight.w600,
                      color: isSelected ? AppColors.white : const Color(0xFF334155),
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: const Color(0xFF7C3AED),
                  backgroundColor: const Color(0xFFF1F5F9),
                  checkmarkColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.full),
                  ),
                  side: BorderSide(
                    color: isSelected ? const Color(0xFF7C3AED) : const Color(0xFFE2E8F0),
                  ),
                  onSelected: (_) => setState(() => _selectedDays = days),
                );
              }).toList(),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Reason selector
            const Text(
              'Reason for Pause',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: _reasons.map((reason) {
                final isSelected = _selectedReason == reason;
                return ChoiceChip(
                  label: Text(
                    reason,
                    style: TextStyle(
                      fontSize: 12,
                      color: isSelected ? const Color(0xFF7C3AED) : const Color(0xFF334155),
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: const Color(0xFFEDE9FE),
                  backgroundColor: const Color(0xFFF8FAFC),
                  checkmarkColor: const Color(0xFF7C3AED),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.full),
                  ),
                  side: BorderSide(
                    color: isSelected ? const Color(0xFF7C3AED) : const Color(0xFFE2E8F0),
                  ),
                  onSelected: (_) => setState(() => _selectedReason = reason),
                );
              }).toList(),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Summary Card
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(AppRadii.lg),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Next Renewal Date:',
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                      Text(
                        formattedRenewal,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                          fontFamily: 'ClashDisplay',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Days Saved:',
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                      Text(
                        '100% Guaranteed',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF059669),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Unfreeze Policy:',
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                      Text(
                        'Resume anytime with 1-tap',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            // Confirm Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _confirmFreeze,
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
                        'Confirm Pause ($_selectedDays Days)',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'ClashDisplay',
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
