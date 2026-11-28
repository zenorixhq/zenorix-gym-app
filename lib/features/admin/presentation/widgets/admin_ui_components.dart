import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Design tokens matching `admin.html` & existing Unit 45 Studio aesthetics
class AdminTheme {
  static const Color bg = Color(0xFFF7F7F7);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE8E6EE);
  static const Color textPrimary = Color(0xFF191A21);
  static const Color textSecondary = Color(0xFF686373);
  static const Color textMuted = Color(0xFF777777);
  static const Color primaryPurple = Color(0xFF683AD1);
  static const Color linkPurple = Color(0xFF7245B8);
  static const Color barPurple = Color(0xFFAB81D9);
  static const Color lavenderBg = Color(0xFFEEE5FC);
  static const Color lavenderInk = Color(0xFF6736A5);
  static const Color tagBg = Color(0xFFF1EAFA);
  static const Color tagInk = Color(0xFF64419D);
  static const Color heroBorder = Color(0xFFDDD1F2);
  static const Color heroHeading = Color(0xFF45216E);
  static const Color goldBorder = Color(0xFFD4B151);

  static const LinearGradient purpleHeroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF330654), Color(0xFF9235E8)],
  );

  static const LinearGradient renewHeroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEDE4FA), Color(0xFFF6F1FA)],
  );
}

class AdminCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const AdminCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AdminTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AdminTheme.border),
      ),
      child: child,
    );

    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: content,
    );
  }
}

class AdminStatCard extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onTap;

  const AdminStatCard({
    super.key,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              fontFamily: 'Satoshi',
              color: AdminTheme.textMuted,
              letterSpacing: 0.7,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w600,
              fontFamily: 'ClashDisplay',
              color: AdminTheme.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class AdminTagPill extends StatelessWidget {
  final String text;
  final Color bgColor;
  final Color textColor;

  const AdminTagPill({
    super.key,
    required this.text,
    this.bgColor = AdminTheme.tagBg,
    this.textColor = AdminTheme.tagInk,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadii.full),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          fontFamily: 'Satoshi',
          color: textColor,
        ),
      ),
    );
  }
}

class AdminSubPageAppBar extends StatelessWidget {
  final String title;
  final VoidCallback onBack;
  final Widget? trailing;

  const AdminSubPageAppBar({
    super.key,
    required this.title,
    required this.onBack,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: onBack,
              borderRadius: BorderRadius.circular(20),
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(
                  Icons.chevron_left_rounded,
                  size: 28,
                  color: AdminTheme.textPrimary,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 42),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w600,
                fontFamily: 'ClashDisplay',
                color: AdminTheme.textPrimary,
                letterSpacing: -0.3,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (trailing != null)
            Align(
              alignment: Alignment.centerRight,
              child: trailing!,
            ),
        ],
      ),
    );
  }
}

class AdminBarChart extends StatelessWidget {
  final Map<String, int> data;
  final double height;

  const AdminBarChart({
    super.key,
    required this.data,
    this.height = 112,
  });

  @override
  Widget build(BuildContext context) {
    final entries = data.entries.toList();
    final maxVal = entries.fold<int>(
      1,
      (prev, e) => e.value > prev ? e.value : prev,
    );

    return SizedBox(
      height: height + 48,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: entries.map((e) {
          final ratio = maxVal > 0 ? (e.value / maxVal).clamp(0.0, 1.0) : 0.0;
          final barH = e.value == 0 ? 4.0 : (ratio * height).clamp(10.0, height);
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '${e.value}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'ClashDisplay',
                    color: AdminTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 5),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  width: 24,
                  height: barH,
                  decoration: BoxDecoration(
                    color: e.value == 0
                        ? const Color(0xFFEAE5F3)
                        : AdminTheme.barPurple,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  e.key,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontFamily: 'Satoshi',
                    fontWeight: FontWeight.w600,
                    color: AdminTheme.textMuted,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class AdminFloatingDock extends StatelessWidget {
  final int currentTab;
  final ValueChanged<int> onSelectTab;

  const AdminFloatingDock({
    super.key,
    required this.currentTab,
    required this.onSelectTab,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 482),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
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
            borderRadius: BorderRadius.circular(18),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AdminTheme.goldBorder,
                  width: 1.8,
                ),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF54420F),
                    Color(0xFF251815),
                    Color(0xFF39220B),
                  ],
                  stops: [0.0, 0.55, 1.0],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    _dockItem(0, 'Home', Icons.home_outlined),
                    _dockItem(1, 'Members', Icons.groups_outlined),
                    _dockItem(2, 'Finance', Icons.currency_rupee_rounded),
                    _dockItem(3, 'Manage', Icons.grid_view_rounded),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dockItem(int index, String label, IconData icon) {
    final isSelected = currentTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => onSelectTab(index),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? Colors.white.withValues(alpha: 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 19,
                color: isSelected ? Colors.white : const Color(0xFFDFD6C8),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  fontFamily: 'ClashDisplay',
                  color: isSelected ? Colors.white : const Color(0xFFDFD6C8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared rounded dialog wrapper for Admin forms & confirmations
Future<T?> showAdminModal<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return showDialog<T>(
    context: context,
    barrierColor: const Color(0x70191222),
    builder: (ctx) => Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: builder(ctx),
        ),
      ),
    ),
  );
}
