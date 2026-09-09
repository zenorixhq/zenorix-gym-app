import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/profile_menu_tile.dart';
import 'package:flutter/material.dart';

class ProfileMenuSection extends StatelessWidget {
  final String title;
  final List<ProfileMenuTile> items;

  const ProfileMenuSection({
    super.key,
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Text(title.toUpperCase(), style: AppTypography.sectionLabel),

        ...List.generate(items.length, (index) => items[index]),
      ],
    );
  }
}
