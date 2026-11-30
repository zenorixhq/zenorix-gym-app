import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/badges/services/achievement_notification_service.dart';
import 'package:fitnessapp/features/inbody/services/inbody_service.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class EditGoalPhysiqueDialog extends StatefulWidget {
  final CoachMember? targetMember;

  const EditGoalPhysiqueDialog({super.key, this.targetMember});

  static Future<void> show(BuildContext context, {CoachMember? targetMember}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditGoalPhysiqueDialog(targetMember: targetMember),
    );
  }

  @override
  State<EditGoalPhysiqueDialog> createState() => _EditGoalPhysiqueDialogState();
}

class _EditGoalPhysiqueDialogState extends State<EditGoalPhysiqueDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _targetWeightController;
  late final TextEditingController _targetBodyFatController;
  late final TextEditingController _targetMuscleController;

  late int _selectedWeeks;
  bool _isLoading = false;

  final List<int> _weekOptions = [4, 8, 12, 16, 24];

  @override
  void initState() {
    super.initState();
    final cur = widget.targetMember != null
        ? InbodyService.getGoalRecordForMember(widget.targetMember!)
        : InbodyService.current;
    _targetWeightController =
        TextEditingController(text: cur.targetWeight.toStringAsFixed(1));
    _targetBodyFatController =
        TextEditingController(text: cur.targetBodyFat.toStringAsFixed(1));
    _targetMuscleController =
        TextEditingController(text: cur.targetMuscle.toStringAsFixed(1));
    _selectedWeeks = cur.targetWeeks > 0 ? cur.targetWeeks : 12;
  }

  @override
  void dispose() {
    _targetWeightController.dispose();
    _targetBodyFatController.dispose();
    _targetMuscleController.dispose();
    super.dispose();
  }

  Future<void> _submitGoals() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final weight = double.tryParse(_targetWeightController.text) ?? 75.0;
    final fat = double.tryParse(_targetBodyFatController.text) ?? 18.0;
    final muscle = double.tryParse(_targetMuscleController.text) ?? 38.5;

    if (widget.targetMember != null) {
      await InbodyService.updateMemberPhysiqueGoals(
        member: widget.targetMember!,
        targetWeight: weight,
        targetBodyFat: fat,
        targetMuscle: muscle,
        targetWeeks: _selectedWeeks,
      );
      if (!mounted) return;
      setState(() => _isLoading = false);
      Navigator.of(context).pop();
      final messenger = ScaffoldMessenger.maybeOf(
        AppRoutes.rootNavigatorKey.currentContext ?? context,
      );
      messenger?.showSnackBar(
        SnackBar(
          content: Text('Updated goal physique for ${widget.targetMember!.name}'),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    await InbodyService.updatePhysiqueGoals(
      targetWeight: weight,
      targetBodyFat: fat,
      targetMuscle: muscle,
      targetWeeks: _selectedWeeks,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);
    Navigator.of(context).pop();

    final targetContext =
        AppRoutes.rootNavigatorKey.currentContext ?? context;

    final cur = InbodyService.current;
    final currentWeight = cur.weight;
    final currentFat = cur.bodyFatPercent;

    // 1. Always celebrate locking in a new physique goal (+250 XP)
    AchievementNotificationService.notifyGoalLocked(
      targetContext,
      targetFat: fat,
      targetWeight: weight,
      weeks: _selectedWeeks,
    );

    // 2. If current body fat meets or beats the target fat % (+500 XP)
    if (currentFat <= fat) {
      AchievementNotificationService.notifyBodyFatGoal(
        targetContext,
        targetFat: fat,
        actualFat: currentFat,
      );
    }

    // 3. If target weight is achieved (+400 XP)
    if ((currentWeight - weight).abs() <= 0.5) {
      AchievementNotificationService.notifyPhysiqueGoal(
        targetContext,
        message:
            'Goal Achieved! You reached your target weight of ${weight.toStringAsFixed(1)}kg!',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Minimal drag handle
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
                const SizedBox(height: AppSpacing.md),

                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        HugeIcon(
                          icon: HugeIcons.strokeRoundedTarget03,
                          size: 20,
                          color: Color(0xFF7C3AED),
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Text(
                          'SET PHYSIQUE GOALS',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'ClashDisplay',
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Timeframe Chips
                const Text(
                  'TIMEFRAME',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF64748B),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _weekOptions.map((weeks) {
                      final isSelected = _selectedWeeks == weeks;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('$weeks Weeks'),
                          selected: isSelected,
                          onSelected: (val) {
                            if (val) setState(() => _selectedWeeks = weeks);
                          },
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'ClashDisplay',
                            color: isSelected ? Colors.white : const Color(0xFF475569),
                          ),
                          backgroundColor: const Color(0xFFF1F5F9),
                          selectedColor: const Color(0xFF7C3AED),
                          showCheckmark: false,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadii.full),
                            side: BorderSide(
                              color: isSelected
                                  ? const Color(0xFF7C3AED)
                                  : Colors.transparent,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Target Weight
                _buildGoalField(
                  controller: _targetWeightController,
                  label: 'Target Weight',
                  unit: 'kg',
                  icon: HugeIcons.strokeRoundedWeightScale,
                  helper: 'Goal weight at end of period',
                ),
                const SizedBox(height: AppSpacing.md),

                // Target Body Fat & Muscle side by side
                Row(
                  children: [
                    Expanded(
                      child: _buildGoalField(
                        controller: _targetBodyFatController,
                        label: 'Target Body Fat',
                        unit: '%',
                        icon: HugeIcons.strokeRoundedFire,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _buildGoalField(
                        controller: _targetMuscleController,
                        label: 'Target Muscle',
                        unit: 'kg',
                        icon: HugeIcons.strokeRoundedBodyPartMuscle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),

                // Save Action Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submitGoals,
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
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Save Goals',
                            style: TextStyle(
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
      ),
    );
  }

  Widget _buildGoalField({
    required TextEditingController controller,
    required String label,
    required String unit,
    required dynamic icon,
    String? helper,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            HugeIcon(icon: icon, size: 13, color: const Color(0xFF64748B)),
            const SizedBox(width: 4),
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
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            suffixText: unit,
            suffixStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF7C3AED),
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
              borderSide: const BorderSide(color: Color(0xFF7C3AED), width: 1.5),
            ),
          ),
          validator: (val) {
            if (val == null || val.trim().isEmpty) return 'Required';
            final numVal = double.tryParse(val.trim());
            if (numVal == null || numVal <= 0) return 'Invalid';
            return null;
          },
        ),
      ],
    );
  }
}
