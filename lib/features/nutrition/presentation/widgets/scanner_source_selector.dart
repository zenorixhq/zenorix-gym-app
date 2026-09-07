import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/features/nutrition/models/scanner_source.dart';
import 'package:flutter/material.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
            icon: "assets/icons/camera.svg",
            label: 'Camera',
            selected: selectedSource == ScannerSource.camera,
            onTap: () {
              onSourceChanged(ScannerSource.camera);
            },
          ),
        ),

        const SizedBox(width: AppSpacing.md),

        Expanded(
          child: _ScannerSourceButton(
            icon: "assets/icons/barcode.svg",
            label: 'Bar Code',
            selected: selectedSource == ScannerSource.barcode,
            onTap: () {
              onSourceChanged(ScannerSource.barcode);
            },
          ),
        ),

        const SizedBox(width: AppSpacing.md),

        Expanded(
          child: _ScannerSourceButton(
            icon: "assets/icons/gallery.svg",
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
  final String icon;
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
      color: selected ? AppColors.white : const Color(0x80FFFFFF),
      borderRadius: BorderRadius.circular(AppRadii.xl),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        child: SizedBox(
          height: 78,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                icon,
                width: 20,
                height: 18,
                colorFilter: ColorFilter.mode(
                  selected
                      ? const Color(0xFF9132DB)
                      : const Color(0x80000000),
                  BlendMode.srcIn,
                ),
              ),

              const SizedBox(height: AppSpacing.xs),

              Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'ClashDisplay',
                  color: selected
                      ? const Color(0xFF121212)
                      : const Color(0x80000000),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
