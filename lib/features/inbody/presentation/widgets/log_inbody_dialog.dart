import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/inbody/services/inbody_import_parser.dart';
import 'package:fitnessapp/features/inbody/services/inbody_service.dart';
import 'package:fitnessapp/features/profile/services/user_profile_service.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LogInbodyDialog extends StatefulWidget {
  const LogInbodyDialog({super.key});

  static Future<bool?> show(BuildContext context) {
    return showModalBottomSheet<bool>(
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
  String _source = 'manual';
  Map<String, dynamic> _extraMetrics = const {};

  void _applyParsedScan(ParsedInbodyScan scan, {required String source}) {
    setState(() {
      _source = source;
      _extraMetrics = scan.extraMetrics;
      if (scan.weight != null) {
        _weightController.text = scan.weight!.toStringAsFixed(1);
      }
      if (scan.bodyFatPercent != null) {
        _bodyFatController.text = scan.bodyFatPercent!.toStringAsFixed(1);
      }
      if (scan.muscleMass != null) {
        _muscleMassController.text = scan.muscleMass!.toStringAsFixed(1);
      }
      if (scan.waterContent != null) {
        _waterContentController.text = scan.waterContent!.toStringAsFixed(1);
      }
      if (scan.skeletalMass != null) {
        _skeletalMassController.text = scan.skeletalMass!.toStringAsFixed(1);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('InBody metrics auto-filled! Review and tap Save.'),
        backgroundColor: Color(0xFF10B981),
      ),
    );
  }

  Future<void> _scanInbodyQr() async {
    final raw = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black,
      builder: (ctx) => SizedBox(
        height: MediaQuery.of(ctx).size.height * 0.65,
        child: Stack(
          children: [
            MobileScanner(
              onDetect: (capture) {
                final code = capture.barcodes.firstOrNull?.rawValue;
                if (code != null && code.isNotEmpty) {
                  Navigator.of(ctx).pop(code);
                }
              },
            ),
            Positioned(
              top: 16,
              right: 16,
              child: IconButton(
                onPressed: () => Navigator.of(ctx).pop(),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ),
            const Positioned(
              bottom: 24,
              left: 24,
              right: 24,
              child: Text(
                'Point camera at the QR code on your InBody result sheet',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
    if (raw == null || !mounted) return;
    final parsed = InbodyImportParser.parseQrOrText(raw);
    if (parsed != null) {
      _applyParsedScan(parsed, source: 'qr_scan');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('QR scanned, but no InBody metrics were recognized.'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  Future<void> _pasteResultText() async {
    final ctrl = TextEditingController();
    final pasted = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Paste InBody Result Text'),
        content: TextField(
          controller: ctrl,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'e.g. Weight 76.2 kg, PBF 19.4%, SMM 34.8 kg, TBW 42.1',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text),
            child: const Text('Auto-Fill'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (pasted == null || !mounted) return;
    final parsed = InbodyImportParser.parseQrOrText(pasted);
    if (parsed != null) {
      _applyParsedScan(parsed, source: 'sheet_scan');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not detect InBody metrics in the pasted text.'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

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

  Future<void> _syncFromMachine() async {
    final profile = UserProfileService.currentProfile;
    final phoneCtrl = TextEditingController(text: profile.phone);
    final machineIdCtrl = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sync from InBody Machine'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter your phone number or the User ID entered on the InBody machine:',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                hintText: 'e.g. 9876543210',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: machineIdCtrl,
              decoration: const InputDecoration(
                labelText: 'Machine User ID (optional)',
                hintText: 'e.g. Jane Doe or Member Code',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7C3AED),
              foregroundColor: Colors.white,
            ),
            child: const Text('Fetch Scan'),
          ),
        ],
      ),
    );

    final phone = phoneCtrl.text.trim();
    final machineId = machineIdCtrl.text.trim();
    phoneCtrl.dispose();
    machineIdCtrl.dispose();

    if (confirmed != true || !mounted) return;
    if (phone.isEmpty && machineId.isEmpty) return;

    setState(() => _isLoading = true);
    try {
      String? chosenDatetime;
      if (machineId.isNotEmpty) {
        final datetimes = await InbodyService.fetchMachineDatetimes(
          phone: phone,
          machineUserId: machineId,
        );
        if (datetimes.length > 1 && mounted) {
          chosenDatetime = await showDialog<String>(
            context: context,
            builder: (ctx) => SimpleDialog(
              title: const Text('Select Your Scan Timestamp'),
              children: datetimes.reversed.take(10).map((dt) {
                return SimpleDialogOption(
                  onPressed: () => Navigator.of(ctx).pop(dt),
                  child: Text(dt),
                );
              }).toList(),
            ),
          );
          if (chosenDatetime == null) {
            if (mounted) setState(() => _isLoading = false);
            return;
          }
        }
      }

      String? authUserId;
      try {
        authUserId = Supabase.instance.client.auth.currentUser?.id;
      } catch (_) {}

      final record = await InbodyService.claimOrPullForPhone(
        phone,
        userId: authUserId,
        machineUserId: machineId.isNotEmpty ? machineId : null,
        datetimes: chosenDatetime,
      );

      if (!mounted) return;
      if (record != null) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Synced latest InBody scan from machine!'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No matching machine scan found for that ID/phone.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _submitScan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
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
        source: _source,
        extraMetrics: _extraMetrics,
      );

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      debugPrint('Error logging inbody scan: $e');
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving scan: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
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
                  'Scan your InBody result QR, paste sheet text, or enter metrics manually.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _scanInbodyQr,
                        icon: const Icon(Icons.qr_code_scanner_rounded, size: 16),
                        label: const Text('Scan QR', style: TextStyle(fontSize: 12)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF7C3AED),
                          side: const BorderSide(color: Color(0xFFE9D5FF)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pasteResultText,
                        icon: const Icon(Icons.document_scanner_outlined, size: 16),
                        label: const Text('Paste Sheet', style: TextStyle(fontSize: 12)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF0284C7),
                          side: const BorderSide(color: Color(0xFFBAE6FD)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _isLoading ? null : _syncFromMachine,
                    icon: const Icon(Icons.cloud_download_outlined, size: 16),
                    label: const Text(
                      'Sync from InBody Machine',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF059669),
                      side: const BorderSide(color: Color(0xFFA7F3D0)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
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
