import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/community/models/leaderboard_model.dart';
import 'package:fitnessapp/features/community/services/community_service.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:flutter/material.dart';

class LeaderboardTab extends StatefulWidget {
  const LeaderboardTab({super.key});

  @override
  State<LeaderboardTab> createState() => _LeaderboardTabState();
}

class _LeaderboardTabState extends State<LeaderboardTab> {
  final List<String> _categories = ['Steps', 'Volume', 'Streak'];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: CommunityService.activeLeaderboardTabNotifier,
      builder: (context, activeMetric, _) {
        final entries = CommunityService.getLeaderboard(activeMetric);
        final top3 = entries.take(3).toList();
        final rest = entries.skip(3).toList();
        final currentUserEntry = entries.firstWhere(
          (e) => e.isCurrentUser,
          orElse: () => entries.first,
        );

        return Column(
          children: [
            // Metric Switcher Chips
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              height: 40,
              child: Row(
                children: _categories.map((cat) {
                  final isSel = activeMetric == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            cat == 'Steps'
                                ? Icons.directions_walk_rounded
                                : (cat == 'Volume'
                                    ? Icons.fitness_center_rounded
                                    : Icons.local_fire_department_rounded),
                            size: 14,
                            color: isSel
                                ? Colors.white
                                : const Color(0xFF64748B),
                          ),
                          const SizedBox(width: 4),
                          Text(cat),
                        ],
                      ),
                      selected: isSel,
                      onSelected: (_) {
                        CommunityService.activeLeaderboardTabNotifier.value = cat;
                      },
                      selectedColor: const Color(0xFF7C3AED),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                        color: isSel ? Colors.white : const Color(0xFF475569),
                        fontFamily: 'ClashDisplay',
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.full),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Top 3 Podium
            if (top3.length >= 3)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Rank 2 (Silver)
                    Expanded(child: _buildPodiumColumn(top3[1], 2)),
                    const SizedBox(width: 8),
                    // Rank 1 (Gold - Center & Elevated)
                    Expanded(child: _buildPodiumColumn(top3[0], 1)),
                    const SizedBox(width: 8),
                    // Rank 3 (Bronze)
                    Expanded(child: _buildPodiumColumn(top3[2], 3)),
                  ],
                ),
              ),

            const SizedBox(height: AppSpacing.xl),

            // Remaining Leaderboard List
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Column(
                children: rest.map((entry) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: entry.isCurrentUser
                          ? const Color(0xFFEDE9FE)
                          : AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      border: Border.all(
                        color: entry.isCurrentUser
                            ? const Color(0xFFC084FC)
                            : const Color(0xFFE2E8F0),
                        width: entry.isCurrentUser ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 24,
                          child: Text(
                            '#${entry.rank}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'ClashDisplay',
                              color: entry.isCurrentUser
                                  ? const Color(0xFF7C3AED)
                                  : const Color(0xFF64748B),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadii.full),
                          child: ProfileImageService.buildAvatarWidget(
                            entry.avatar,
                            size: 38,
                            fallback: Container(
                              width: 38,
                              height: 38,
                              color: const Color(0xFF7C3AED),
                              child: Center(
                                child: Text(
                                  entry.name.isNotEmpty
                                      ? entry.name[0].toUpperCase()
                                      : 'U',
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      entry.name,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        fontFamily: 'ClashDisplay',
                                        color: entry.isCurrentUser
                                            ? const Color(0xFF6D28D9)
                                            : const Color(0xFF0F172A),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (entry.isCurrentUser) ...[
                                    const SizedBox(width: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF7C3AED),
                                        borderRadius:
                                            BorderRadius.circular(AppRadii.full),
                                      ),
                                      child: const Text(
                                        'YOU',
                                        style: TextStyle(
                                          fontSize: 8.5,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              Text(
                                entry.subtitle,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          entry.valueText,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'ClashDisplay',
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            // Pinned Current User Rank Banner
            Container(
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF7C3AED), Color(0xFF4F46E5)],
                ),
                borderRadius: BorderRadius.circular(AppRadii.xl),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.military_tech_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Rank: #${currentUserEntry.rank} in Unit 45',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'ClashDisplay',
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Current score: ${currentUserEntry.valueText} · Keep climbing!',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPodiumColumn(LeaderboardEntry entry, int rank) {
    final isGold = rank == 1;
    final isSilver = rank == 2;
    final height = isGold ? 110.0 : (isSilver ? 90.0 : 75.0);
    final medalColor = isGold
        ? const Color(0xFFF59E0B)
        : (isSilver ? const Color(0xFF94A3B8) : const Color(0xFFD97706));

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: medalColor, width: 2.5),
              ),
              child: ClipOval(
                child: ProfileImageService.buildAvatarWidget(
                  entry.avatar,
                  size: isGold ? 54 : 46,
                  fallback: Container(
                    width: isGold ? 54 : 46,
                    height: isGold ? 54 : 46,
                    color: const Color(0xFF7C3AED),
                    child: Center(
                      child: Text(
                        entry.name.isNotEmpty
                            ? entry.name[0].toUpperCase()
                            : 'U',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -4,
              right: -4,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: medalColor,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$rank',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          entry.name.split(' ').first,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            fontFamily: 'ClashDisplay',
            color: Color(0xFF0F172A),
          ),
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          entry.valueText,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: medalColor,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            color: medalColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: Border.all(color: medalColor.withValues(alpha: 0.3)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.emoji_events_rounded,
                color: medalColor,
                size: isGold ? 26 : 20,
              ),
              Text(
                '#$rank',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'ClashDisplay',
                  color: medalColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
