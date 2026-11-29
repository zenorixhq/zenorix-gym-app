import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class Unit45DockItem {
  final String label;
  final IconData? icon;
  final String? activeSvg;
  final String? inactiveSvg;

  const Unit45DockItem({
    required this.label,
    this.icon,
    this.activeSvg,
    this.inactiveSvg,
  });
}

/// Shared floating bottom navigation dock used identically across Client,
/// Trainer, and Admin views (exact same size, position, rounded highlight box,
/// icon sizing, typography, and zero Material InkRipple glow).
class Unit45FloatingDock extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<Unit45DockItem> items;

  const Unit45FloatingDock({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 480),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.xl),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(182, 164, 47, 0.25),
                blurRadius: 9.33,
                spreadRadius: 1,
              ),
              BoxShadow(
                color: Color.fromRGBO(219, 203, 96, 0.45),
                blurRadius: 18,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.xl),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.xl),
                border: Border.all(
                  color: const Color.fromRGBO(206, 190, 85, 1),
                  width: 2,
                ),
                image: const DecorationImage(
                  image: AssetImage('assets/images/navbar_bg.png'),
                  fit: BoxFit.fill,
                  opacity: 0.4,
                  colorFilter: ColorFilter.mode(
                    Color(0xFF432600),
                    BlendMode.darken,
                  ),
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.06),
                      Colors.black.withValues(alpha: 0.08),
                    ],
                  ),
                ),
                child: Row(
                  children: items.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final item = entry.value;
                    final isSelected = currentIndex == idx;
                    final color =
                        isSelected ? Colors.white : const Color(0xFFDFD6C8);

                    Widget iconWidget;
                    if (item.activeSvg != null && item.inactiveSvg != null) {
                      iconWidget = SvgPicture.asset(
                        isSelected ? item.activeSvg! : item.inactiveSvg!,
                        width: 20,
                        height: 20,
                        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                      );
                    } else {
                      iconWidget = Icon(
                        item.icon ?? Icons.circle,
                        size: 20,
                        color: color,
                      );
                    }

                    return Expanded(
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          onTap: () => onTap(idx),
                          borderRadius: BorderRadius.circular(14),
                          splashColor: Colors.white.withValues(alpha: 0.24),
                          highlightColor: Colors.white.withValues(alpha: 0.10),
                          splashFactory: InkRipple.splashFactory,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.white.withValues(alpha: 0.16)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedScale(
                                  scale: (!kIsWeb && isSelected) ? 1.12 : 1.0,
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeOutCubic,
                                  child: iconWidget,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  item.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: color,
                                    fontFamily: 'ClashDisplay',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
