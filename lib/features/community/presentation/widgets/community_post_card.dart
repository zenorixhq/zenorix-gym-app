import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/community/models/community_post_model.dart';
import 'package:fitnessapp/features/community/presentation/widgets/post_comments_modal.dart';
import 'package:fitnessapp/features/community/services/community_service.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:fitnessapp/features/profile/services/user_profile_service.dart';
import 'package:flutter/material.dart';

class CommunityPostCard extends StatelessWidget {
  final CommunityPost post;

  const CommunityPostCard({super.key, required this.post});

  String _formatTimeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else {
      return '${diff.inDays}d ago';
    }
  }

  Color _getBadgeColor(String badge) {
    if (badge.contains('Admin') || badge.contains('Owner')) return const Color(0xFF330654);
    if (badge.contains('Coach')) return const Color(0xFF7C3AED);
    if (badge.contains('Elite')) return const Color(0xFFD97706);
    if (badge.contains('Mobility')) return const Color(0xFF10B981);
    return const Color(0xFF2563EB);
  }

  Widget _buildMonogramAvatar(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    final initials = parts.isEmpty
        ? 'U'
        : (parts.length == 1
            ? parts.first[0].toUpperCase()
            : '${parts.first[0]}${parts.last[0]}'.toUpperCase());
    return Container(
      width: 44,
      height: 44,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF7C3AED), Color(0xFF5B21B6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            fontFamily: 'ClashDisplay',
          ),
        ),
      ),
    );
  }

  bool _isStockOrEmptyAvatar(String url) {
    final clean = url.trim().toLowerCase();
    return clean.isEmpty ||
        clean.contains('images.unsplash.com') ||
        clean == ProfileImageService.defaultAvatar.toLowerCase() ||
        clean == ProfileImageService.defaultCoachAvatar.toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final badgeColor = _getBadgeColor(post.authorBadge);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.03),
            offset: Offset(0, 4),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author Header
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.full),
                  child: Builder(
                    builder: (context) {
                      final profile = UserProfileService.currentProfile;
                      final isCurrentUserPost =
                          post.authorName.trim().toLowerCase() ==
                                  profile.fullName.trim().toLowerCase() ||
                              (profile.isAdmin &&
                                  (post.authorName == 'Unit 45 Admin' ||
                                      post.authorBadge.contains('Admin')));
                      if (isCurrentUserPost) {
                        final notifier = profile.isTrainer
                            ? ProfileImageService.coachAvatarNotifier
                            : ProfileImageService.avatarNotifier;
                        return ValueListenableBuilder<String>(
                          valueListenable: notifier,
                          builder: (_, activeAvatar, _) {
                            final chosen = activeAvatar.isNotEmpty
                                ? activeAvatar
                                : post.authorAvatar;
                            if (_isStockOrEmptyAvatar(chosen)) {
                              return _buildMonogramAvatar(post.authorName);
                            }
                            return ProfileImageService.buildAvatarWidget(
                              chosen,
                              size: 44,
                              fallback: _buildMonogramAvatar(post.authorName),
                            );
                          },
                        );
                      }
                      if (_isStockOrEmptyAvatar(post.authorAvatar)) {
                        return _buildMonogramAvatar(post.authorName);
                      }
                      return ProfileImageService.buildAvatarWidget(
                        post.authorAvatar,
                        size: 44,
                        fallback: _buildMonogramAvatar(post.authorName),
                      );
                    },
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
                              post.authorName,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'ClashDisplay',
                                color: Color(0xFF0F172A),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(AppRadii.full),
                            ),
                            child: Text(
                              post.authorBadge.toUpperCase(),
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: badgeColor,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatTimeAgo(post.timestamp),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF94A3B8),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Content Text
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Text(
              post.content,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w400,
                color: Color(0xFF334155),
                height: 1.4,
              ),
            ),
          ),

          // Optional Stats Badges
          if (post.stats != null && post.stats!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: post.stats!.entries.map((entry) {
                  final isPr = entry.key.toLowerCase().contains('pr');
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isPr
                          ? const Color(0xFFFEF3C7)
                          : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(AppRadii.full),
                      border: Border.all(
                        color: isPr
                            ? const Color(0xFFFDE68A)
                            : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isPr
                              ? Icons.emoji_events_rounded
                              : Icons.fitness_center_rounded,
                          size: 13,
                          color: isPr
                              ? const Color(0xFFD97706)
                              : const Color(0xFF64748B),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${entry.key}: ${entry.value}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isPr
                                ? const Color(0xFFB45309)
                                : const Color(0xFF334155),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],

          // Optional Post Photo
          if (post.imageUrl != null && post.imageUrl!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.lg),
                child: Image.network(
                  post.imageUrl!,
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox.shrink(),
                ),
              ),
            ),
          ],

          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),

          // Actions Row (Likes, Comments, Share)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: 8,
            ),
            child: Row(
              children: [
                // Like / Kudos Button
                InkWell(
                  onTap: () => CommunityService.toggleLike(post.id),
                  borderRadius: BorderRadius.circular(AppRadii.full),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          post.isLikedByMe
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 19,
                          color: post.isLikedByMe
                              ? const Color(0xFFEF4444)
                              : const Color(0xFF64748B),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${post.likesCount}',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: post.isLikedByMe
                                ? const Color(0xFFEF4444)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: AppSpacing.lg),

                // Comment Button
                InkWell(
                  onTap: () => PostCommentsModal.show(context, post),
                  borderRadius: BorderRadius.circular(AppRadii.full),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 18,
                          color: Color(0xFF64748B),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${post.comments.length}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(),

                // Share Button
                IconButton(
                  icon: const Icon(
                    Icons.share_outlined,
                    size: 18,
                    color: Color(0xFF64748B),
                  ),
                  tooltip: 'Share post',
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Post from ${post.authorName} copied to clipboard!',
                        ),
                        backgroundColor: const Color(0xFF7C3AED),
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
