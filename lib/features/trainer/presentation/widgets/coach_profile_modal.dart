import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_earnings_dialog.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CoachProfileModal extends StatelessWidget {
  final ValueChanged<int> onSelectTab;

  const CoachProfileModal({super.key, required this.onSelectTab});

  static Future<void> show(BuildContext context, {required ValueChanged<int> onSelectTab}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => CoachProfileModal(onSelectTab: onSelectTab),
    );
  }

  @override
  Widget build(BuildContext context) {
    final coachName = AuthService.displayName.isNotEmpty && AuthService.displayName != 'Member'
        ? AuthService.displayName
        : 'Coach Georgia Miller';

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      padding: const EdgeInsets.only(
        top: AppSpacing.md,
        left: AppSpacing.xl,
        right: AppSpacing.xl,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFF7F7F7),
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xxl)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(AppRadii.full),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Coach Profile',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'ClashDisplay',
                    color: Color(0xFF0F172A),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Scrollable Content
            Flexible(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                child: Column(
                  children: [
                    // Identity Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFF8440DF), width: 2.5),
                            ),
                            child: ClipOval(
                              child: Image.network(
                                'https://images.unsplash.com/photo-1594381898411-846e7d193883?auto=format&fit=crop&w=400&q=80',
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => const CircleAvatar(
                                  backgroundColor: Color(0xFF7C3AED),
                                  child: Text('GM', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            coachName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'ClashDisplay',
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Unit45 Fitness Academy · Kochi',
                            style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF1C3),
                              borderRadius: BorderRadius.circular(AppRadii.full),
                            ),
                            child: const Text(
                              'Personal Trainer',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF965D10),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Purple Summary Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF330654), Color(0xFF9235E8)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Trainer Profile',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              fontFamily: 'ClashDisplay',
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Strength · Mobility · Group Conditioning',
                            style: TextStyle(fontSize: 12, color: Color(0xFFEEE1FC)),
                          ),
                          const Divider(color: Colors.white24, height: 24),
                          Text(
                            '${CoachStudioService.membersNotifier.value.length} assigned members · ${CoachStudioService.sessionsNotifier.value.length} sessions today',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Navigation list tiles
                    _buildRowTile(
                      icon: Icons.calendar_today_rounded,
                      title: 'My Schedule',
                      subtitle: '1-on-1 PT and group classes',
                      onTap: () {
                        Navigator.pop(context);
                        onSelectTab(1);
                      },
                    ),
                    const SizedBox(height: 8),
                    _buildRowTile(
                      icon: Icons.groups_rounded,
                      title: 'Assigned Members',
                      subtitle: 'Check-ins, progress and notes',
                      onTap: () {
                        Navigator.pop(context);
                        onSelectTab(2);
                      },
                    ),
                    const SizedBox(height: 8),
                    _buildRowTile(
                      icon: Icons.fitness_center_rounded,
                      title: 'Workout Plans',
                      subtitle: 'Exercises, sets and reps',
                      onTap: () {
                        Navigator.pop(context);
                        onSelectTab(3);
                      },
                    ),
                    const SizedBox(height: 8),
                    _buildRowTile(
                      icon: Icons.payments_rounded,
                      title: 'Earnings & Commissions',
                      subtitle: 'Monthly payouts, splits and session rates',
                      onTap: () {
                        Navigator.pop(context);
                        CoachEarningsDialog.show(context);
                      },
                    ),

                    const SizedBox(height: 16),

                    // Sign Out / Switch to Member Mode Button
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await AuthService.signOut();
                          if (context.mounted) {
                            Navigator.pop(context);
                            context.go(AppRoutes.login);
                          }
                        },
                        icon: const Icon(Icons.logout_rounded, size: 16, color: Color(0xFFEF4444)),
                        label: const Text(
                          'Sign Out from Coach Studio',
                          style: TextStyle(
                            color: Color(0xFFEF4444),
                            fontWeight: FontWeight.w600,
                            fontFamily: 'ClashDisplay',
                            fontSize: 13,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFFECACA)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.lg)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRowTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF0EAFA),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: const Color(0xFF813ADB)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 20, color: Color(0xFF94A3B8)),
          ],
        ),
      ),
    );
  }
}
