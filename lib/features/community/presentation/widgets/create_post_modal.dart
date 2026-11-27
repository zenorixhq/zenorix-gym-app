import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/community/services/community_service.dart';
import 'package:flutter/material.dart';

class CreatePostModal extends StatefulWidget {
  const CreatePostModal({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const CreatePostModal(),
    );
  }

  @override
  State<CreatePostModal> createState() => _CreatePostModalState();
}

class _CreatePostModalState extends State<CreatePostModal> {
  final TextEditingController _contentCtrl = TextEditingController();
  final TextEditingController _prCtrl = TextEditingController();
  final TextEditingController _volumeCtrl = TextEditingController();
  String _selectedCategory = 'Workout Share';

  final List<String> _categories = [
    'Workout Share',
    'New PR',
    'Physique Check',
    'Gym Motivation',
  ];

  @override
  void dispose() {
    _contentCtrl.dispose();
    _prCtrl.dispose();
    _volumeCtrl.dispose();
    super.dispose();
  }

  void _handlePublish() {
    final text = _contentCtrl.text.trim();
    if (text.isEmpty) return;

    Map<String, String>? stats;
    if (_selectedCategory == 'New PR' && _prCtrl.text.isNotEmpty) {
      stats = {'New PR': _prCtrl.text.trim()};
    } else if (_selectedCategory == 'Workout Share' && _volumeCtrl.text.isNotEmpty) {
      stats = {'Volume': '${_volumeCtrl.text.trim()} kg', 'Status': 'Completed'};
    }

    String? imageUrl;
    if (_selectedCategory == 'Physique Check') {
      imageUrl =
          'https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?auto=format&fit=crop&w=800&q=80';
    }

    final messenger = ScaffoldMessenger.maybeOf(context);
    CommunityService.createPost(
      content: text,
      postType: _selectedCategory.toLowerCase(),
      stats: stats,
      imageUrl: imageUrl,
    );

    Navigator.pop(context);

    messenger?.showSnackBar(
      const SnackBar(
        content: Text('Your post is live on the Unit 45 Community Feed! 🎉'),
        backgroundColor: Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: AppSpacing.lg,
        left: AppSpacing.xl,
        right: AppSpacing.xl,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xxl,
      ),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xxl)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(AppRadii.full),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Share with Community',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'ClashDisplay',
                  color: Color(0xFF0F172A),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Category Chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _categories.map((cat) {
              final isSel = _selectedCategory == cat;
              return ChoiceChip(
                label: Text(cat),
                selected: isSel,
                onSelected: (_) => setState(() => _selectedCategory = cat),
                selectedColor: const Color(0xFFEDE9FE),
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                  color: isSel ? const Color(0xFF7C3AED) : const Color(0xFF475569),
                ),
                side: BorderSide(
                  color: isSel ? const Color(0xFF7C3AED) : const Color(0xFFCBD5E1),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.full),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Content Input
          TextField(
            controller: _contentCtrl,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Share a workout PR, question, or motivation with gym members...',
              hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadii.lg),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadii.lg),
                borderSide: const BorderSide(color: Color(0xFF7C3AED)),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Optional Inputs
          if (_selectedCategory == 'New PR')
            TextField(
              controller: _prCtrl,
              decoration: InputDecoration(
                labelText: 'Record Broken (e.g. 140 kg Bench Press)',
                prefixIcon: const Icon(Icons.emoji_events_rounded, color: Color(0xFFD97706)),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
              ),
            )
          else if (_selectedCategory == 'Workout Share')
            TextField(
              controller: _volumeCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Total Volume Lifted (kg)',
                prefixIcon: const Icon(Icons.fitness_center_rounded, color: Color(0xFF7C3AED)),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
              ),
            ),

          const SizedBox(height: AppSpacing.xl),

          // Publish Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _handlePublish,
              icon: const Icon(Icons.send_rounded, size: 16),
              label: const Text(
                'Publish to Community',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'ClashDisplay',
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
