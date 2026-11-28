import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/community/models/community_post_model.dart';
import 'package:fitnessapp/features/community/presentation/widgets/challenges_tab.dart';
import 'package:fitnessapp/features/community/presentation/widgets/community_post_card.dart';
import 'package:fitnessapp/features/community/presentation/widgets/create_post_modal.dart';
import 'package:fitnessapp/features/community/presentation/widgets/leaderboard_tab.dart';
import 'package:fitnessapp/features/community/services/community_service.dart';
import 'package:fitnessapp/shared/widgets/native_tab_transition.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  int _selectedTabIndex = 0; // 0: Feed, 1: Leaderboard, 2: Challenges

  @override
  void initState() {
    super.initState();
    CommunityService.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF0F172A),
            size: 20,
          ),
        ),
        title: const Text(
          'Gym Community',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'ClashDisplay',
            color: Color(0xFF0F172A),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Create Post',
            onPressed: () => CreatePostModal.show(context),
            icon: const Icon(
              Icons.add_circle_outline_rounded,
              color: Color(0xFF7C3AED),
              size: 22,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: _selectedTabIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () => CreatePostModal.show(context),
              backgroundColor: const Color(0xFF7C3AED),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.edit_note_rounded, size: 20),
              label: const Text(
                'Share Post',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontFamily: 'ClashDisplay',
                ),
              ),
            )
          : null,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Segmented Tab Switcher
              Container(
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(AppRadii.full),
                ),
                child: Row(
                  children: [
                    _buildTab(0, 'Feed', Icons.dynamic_feed_rounded),
                    _buildTab(1, 'Leaderboard', Icons.leaderboard_rounded),
                    _buildTab(2, 'Challenges', Icons.military_tech_rounded),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              NativeTabSwitcher(
                tabIndex: _selectedTabIndex,
                child: _selectedTabIndex == 0
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Inspiring Community Banner
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEDE9FE),
                              borderRadius: BorderRadius.circular(AppRadii.lg),
                              border: Border.all(
                                color: const Color(0xFFDDD6FE),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.celebration_rounded,
                                  color: Color(0xFF7C3AED),
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                const Expanded(
                                  child: Text(
                                    'Share your workout PRs, celebrate fellow lifters & join challenges.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF5B21B6),
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => CreatePostModal.show(context),
                                  style: TextButton.styleFrom(
                                    minimumSize: Size.zero,
                                    padding: const EdgeInsets.symmetric(horizontal: 8),
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text(
                                    'Post',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF7C3AED),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: AppSpacing.md),

                          // Posts List
                          ValueListenableBuilder<List<CommunityPost>>(
                            valueListenable: CommunityService.postsNotifier,
                            builder: (context, posts, _) {
                              return ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.lg,
                                ),
                                itemCount: posts.length,
                                separatorBuilder: (context, index) =>
                                    const SizedBox(height: AppSpacing.lg),
                                itemBuilder: (context, index) {
                                  return CommunityPostCard(post: posts[index]);
                                },
                              );
                            },
                          ),
                        ],
                      )
                    : (_selectedTabIndex == 1
                        ? const LeaderboardTab()
                        : const ChallengesTab()),
              ),

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTab(int index, String title, IconData icon) {
    final isSelected = _selectedTabIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _selectedTabIndex = index);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadii.full),
            boxShadow: isSelected
                ? const [
                    BoxShadow(
                      color: Color.fromRGBO(0, 0, 0, 0.08),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: isSelected
                    ? const Color(0xFF7C3AED)
                    : const Color(0xFF64748B),
              ),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight:
                      isSelected ? FontWeight.w700 : FontWeight.w500,
                  fontFamily: 'ClashDisplay',
                  color: isSelected
                      ? const Color(0xFF0F172A)
                      : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
