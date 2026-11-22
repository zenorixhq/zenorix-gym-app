import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:flutter/material.dart';

class CoachDietEditorDialog extends StatefulWidget {
  final int memberId;
  final String memberName;
  final CoachDietPlan initialDietPlan;

  const CoachDietEditorDialog({
    super.key,
    required this.memberId,
    required this.memberName,
    required this.initialDietPlan,
  });

  static void show(
    BuildContext context, {
    required int memberId,
    required String memberName,
    required CoachDietPlan initialDietPlan,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => CoachDietEditorDialog(
        memberId: memberId,
        memberName: memberName,
        initialDietPlan: initialDietPlan,
      ),
    );
  }

  @override
  State<CoachDietEditorDialog> createState() => _CoachDietEditorDialogState();
}

class _CoachDietEditorDialogState extends State<CoachDietEditorDialog> {
  late TextEditingController _calsCtrl;
  late TextEditingController _proteinCtrl;
  late TextEditingController _carbsCtrl;
  late TextEditingController _fatCtrl;
  late TextEditingController _waterCtrl;
  late TextEditingController _notesCtrl;

  String _selectedPreset = '';

  @override
  void initState() {
    super.initState();
    final p = widget.initialDietPlan;
    _calsCtrl = TextEditingController(text: p.calories.toString());
    _proteinCtrl = TextEditingController(text: p.protein.toString());
    _carbsCtrl = TextEditingController(text: p.carbs.toString());
    _fatCtrl = TextEditingController(text: p.fat.toString());
    _waterCtrl = TextEditingController(text: p.waterLiters.toString());
    _notesCtrl = TextEditingController(text: p.notes);
  }

  @override
  void dispose() {
    _calsCtrl.dispose();
    _proteinCtrl.dispose();
    _carbsCtrl.dispose();
    _fatCtrl.dispose();
    _waterCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _applyPreset(String preset) {
    setState(() {
      _selectedPreset = preset;
      if (preset == 'Fat Loss') {
        _calsCtrl.text = '1850';
        _proteinCtrl.text = '145';
        _carbsCtrl.text = '165';
        _fatCtrl.text = '50';
        _waterCtrl.text = '3.5';
        _notesCtrl.text = 'Prioritize lean protein & fiber. Keep 500 kcal deficit on rest days.';
      } else if (preset == 'Maintenance') {
        _calsCtrl.text = '2200';
        _proteinCtrl.text = '165';
        _carbsCtrl.text = '220';
        _fatCtrl.text = '65';
        _waterCtrl.text = '3.0';
        _notesCtrl.text = 'Balanced recomp target. Whole grains, lean poultry & intra-workout hydration.';
      } else if (preset == 'Hypertrophy') {
        _calsCtrl.text = '2650';
        _proteinCtrl.text = '180';
        _carbsCtrl.text = '310';
        _fatCtrl.text = '75';
        _waterCtrl.text = '4.0';
        _notesCtrl.text = 'High carb surrounding training window. 5g creatine daily with meal 1.';
      }
    });
  }

  Future<void> _handleSave() async {
    final updatedPlan = CoachDietPlan(
      calories: int.tryParse(_calsCtrl.text) ?? 2200,
      protein: int.tryParse(_proteinCtrl.text) ?? 160,
      carbs: int.tryParse(_carbsCtrl.text) ?? 220,
      fat: int.tryParse(_fatCtrl.text) ?? 65,
      waterLiters: double.tryParse(_waterCtrl.text) ?? 3.5,
      notes: _notesCtrl.text.trim(),
    );

    await CoachStudioService.setMemberDietPlan(widget.memberId, updatedPlan);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Diet plan synchronized with ${widget.memberName}'s app."),
          backgroundColor: const Color(0xFF16A34A),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Diet & Macro Plan',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'ClashDisplay',
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Assigning targets for ${widget.memberName}',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, size: 22, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // Scrollable content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Presets chips
                  const Text(
                    'QUICK PRESETS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF64748B),
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: ['Fat Loss', 'Maintenance', 'Hypertrophy'].map((preset) {
                      final isSelected = _selectedPreset == preset;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(preset),
                          selected: isSelected,
                          onSelected: (_) => _applyPreset(preset),
                          selectedColor: const Color(0xFF7039C9),
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : const Color(0xFF334155),
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            fontSize: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: isSelected ? const Color(0xFF7039C9) : const Color(0xFFCBD5E1),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  // Daily Calories card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.local_fire_department_rounded, size: 22, color: Color(0xFFD97706)),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'Daily Calorie Target',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                              ),
                              Text('Total energy target per day', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 115,
                          child: TextField(
                            controller: _calsCtrl,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'ClashDisplay',
                              color: Color(0xFF0F172A),
                            ),
                            decoration: InputDecoration(
                              suffixText: 'kcal',
                              suffixStyle: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF94A3B8),
                              ),
                              contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: Color(0xFF7039C9), width: 1.5),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Macros 3-Grid (Protein, Carbs, Fats)
                  const Text(
                    'MACRONUTRIENT TARGETS (GRAMS)',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF64748B),
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      // Protein
                      Expanded(
                        child: _buildMacroInput(
                          label: 'Protein',
                          color: const Color(0xFF7039C9),
                          bgColor: const Color(0xFFF1EAFA),
                          controller: _proteinCtrl,
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Carbs
                      Expanded(
                        child: _buildMacroInput(
                          label: 'Carbs',
                          color: const Color(0xFF2563EB),
                          bgColor: const Color(0xFFEFF6FF),
                          controller: _carbsCtrl,
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Fat
                      Expanded(
                        child: _buildMacroInput(
                          label: 'Fat',
                          color: const Color(0xFFD97706),
                          bgColor: const Color(0xFFFFFBEB),
                          controller: _fatCtrl,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Daily Water
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE0F2FE),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.water_drop_rounded, size: 22, color: Color(0xFF0284C7)),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'Hydration Target',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                              ),
                              Text('Daily water intake in Liters', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 115,
                          child: TextField(
                            controller: _waterCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'ClashDisplay',
                              color: Color(0xFF0F172A),
                            ),
                            decoration: InputDecoration(
                              suffixText: 'L',
                              suffixStyle: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF94A3B8),
                              ),
                              contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: Color(0xFF7039C9), width: 1.5),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Nutrition Guidelines & Notes
                  const Text(
                    'COACH NUTRITION NOTES & INSTRUCTIONS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF64748B),
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: TextField(
                      controller: _notesCtrl,
                      maxLines: 3,
                      style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A)),
                      decoration: const InputDecoration(
                        hintText: 'e.g. Focus on post-workout protein, avoid processed sugar after 7 PM.',
                        hintStyle: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _handleSave,
                      icon: const Icon(Icons.check_circle_rounded, size: 18, color: Colors.white),
                      label: const Text(
                        'Save & Sync to Member App',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'ClashDisplay',
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7039C9),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMacroInput({
    required String label,
    required Color color,
    required Color bgColor,
    required TextEditingController controller,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'ClashDisplay'),
            decoration: InputDecoration(
              suffixText: 'g',
              suffixStyle: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
              contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
              filled: true,
              fillColor: bgColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
