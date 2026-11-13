import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/inbody/services/inbody_service.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class LogInbodyDialog extends StatefulWidget {
  const LogInbodyDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const LogInbodyDialog(),
    );
  }

  @override
  State<LogInbodyDialog> createState() => _LogInbodyDialogState();
}

class _LogInbodyDialogState extends State<LogInbodyDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _weightController;
  late final TextEditingController _bodyFatController;
  late final TextEditingController _muscleMassController;
  late final TextEditingController _waterContentController;
  late final TextEditingController _skeletalMassController;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final cur = InbodyService.current;
    _weightController = TextEditingController(text: cur.weight.toString());
    _bodyFatController = TextEditingController(text: cur.bodyFatPercent.toString());
    _muscleMassController = TextEditingController(text: cur.muscleMass.toString());
    _waterContentController = TextEditingController(text: cur.waterContent.toString());
    _skeletalMassController = TextEditingController(text: cur.skeletalMass.toString());
  }

  @override
  void dispose() {
    _weightController.dispose();
    _bodyFatController.dispose();
    _muscleMassController.dispose();
    _waterContentController.dispose();
    _skeletalMassController.dispose();
    super.dispose();
  }

  Future<void> _submitScan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final weight = double.tryParse(_weightController.text) ?? 78.4;
    final bodyFat = double.tryParse(_bodyFatController.text) ?? 22.6;
    final muscle = double.tryParse(_muscleMassController.text) ?? 32.4;
    final water = double.tryParse(_waterContentController.text) ?? 58.2;
    final skeletal = double.tryParse(_skeletalMassController.text) ?? 31.8;

    await InbodyService.logScan(
      weight: weight,
      bodyFatPercent: bodyFat,
      muscleMass: muscle,
      waterContent: water,
      skeletalMass: skeletal,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);
    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Color(0xFF10B981), size: 20),
            SizedBox(width: 8),
            Text(
              'InBody scan synced to cloud!',
              style: TextStyle(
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
                // Handle bar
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        HugeIcon(
                          icon: HugeIcons.strokeRoundedActivity03,
                          size: 22,
                          color: Color(0xFF7C3AED),
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Text(
                          'LOG INBODY SCAN',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'ClashDisplay',
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close, size: 22, color: Colors.grey),
                    ),
                  ],
                ),
                const Text(
                  'Enter the latest metrics from your gym InBody machine scan.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Weight & Body Fat row
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricField(
                        controller: _weightController,
                        label: 'Weight',
                        unit: 'kg',
                        icon: HugeIcons.strokeRoundedWeightScale,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _buildMetricField(
                        controller: _bodyFatController,
                        label: 'Body Fat',
                        unit: '%',
                        icon: HugeIcons.strokeRoundedFire,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Muscle Mass & Skeletal Mass row
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricField(
                        controller: _muscleMassController,
                        label: 'Muscle Mass',
                        unit: 'kg',
                        icon: HugeIcons.strokeRoundedBodyPartMuscle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _buildMetricField(
                        controller: _skeletalMassController,
                        label: 'Skeletal Mass',
                        unit: 'kg',
                        icon: HugeIcons.strokeRoundedBone01,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Water Content
                _buildMetricField(
                  controller: _waterContentController,
                  label: 'Water Content',
                  unit: '%',
                  icon: HugeIcons.strokeRoundedDroplet,
                ),
                const SizedBox(height: AppSpacing.xl),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submitScan,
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
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.cloud_upload_outlined, size: 20),
                              SizedBox(width: AppSpacing.sm),
                              Text(
                                'Save Scan to Cloud',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'ClashDisplay',
                                ),
                              ),
                            ],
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

  Widget _buildMetricField({
    required TextEditingController controller,
    required String label,
    required String unit,
    required dynamic icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            HugeIcon(icon: icon, size: 14, color: const Color(0xFF64748B)),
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
            if (double.tryParse(val.trim()) == null) return 'Invalid';
            return null;
          },
        ),
      ],
    );
  }
}
