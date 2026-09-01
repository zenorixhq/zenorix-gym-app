import 'package:fitnessapp/features/nutrition/models/scanner_source.dart';
import 'package:flutter/material.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:hugeicons/hugeicons.dart';

class ScannerSourceSelector extends StatelessWidget {
  final ScannerSource selectedSource;
  final ValueChanged<ScannerSource> onSourceChanged;

  const ScannerSourceSelector({
    super.key,
    required this.selectedSource,
    required this.onSourceChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ScannerSourceButton(
            icon: HugeIcons.strokeRoundedCamera01,
            label: 'Camera',
            selected: selectedSource == ScannerSource.camera,
            onTap: () {
              onSourceChanged(ScannerSource.camera);
            },
          ),
        ),

        const SizedBox(width: AppSpacing.sm),

        Expanded(
          child: _ScannerSourceButton(
            icon: HugeIcons.strokeRoundedCamera01,
            label: 'Bar Code',
            selected: selectedSource == ScannerSource.barcode,
            onTap: () {
              onSourceChanged(ScannerSource.barcode);
            },
          ),
        ),

        const SizedBox(width: AppSpacing.sm),

        Expanded(
          child: _ScannerSourceButton(
            icon: HugeIcons.strokeRoundedImage01,
            label: 'Gallery',
            selected: selectedSource == ScannerSource.gallery,
            onTap: () {
              onSourceChanged(ScannerSource.gallery);
            },
          ),
        ),
      ],
    );
  }
}

class _ScannerSourceButton extends StatelessWidget {
  final dynamic icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ScannerSourceButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? Colors.white : const Color(0xFF929292),
      borderRadius: BorderRadius.circular(AppRadii.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: SizedBox(
          height: 78,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              HugeIcon(
                icon: icon,
                size: 20,
                color: selected
                    ? const Color(0xFF7C3AED)
                    : const Color(0xFF555555),
              ),

              const SizedBox(height: AppSpacing.xs),

              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'ClashDisplay',
                  color: selected
                      ? const Color(0xFF252525)
                      : const Color(0xFF555555),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
