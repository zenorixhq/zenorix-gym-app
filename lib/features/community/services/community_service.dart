import 'dart:convert';
import 'package:fitnessapp/core/sync/gym_sync_service.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/community/models/community_post_model.dart';
import 'package:fitnessapp/features/community/models/gym_challenge_model.dart';
import 'package:fitnessapp/features/community/models/leaderboard_model.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:fitnessapp/features/profile/services/user_profile_service.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CommunityService {
  static const String _postsStorageKey = 'u45_community_posts_v1';
  static const String _challengesStorageKey = 'u45_community_challenges_v1';

  static final ValueNotifier<List<CommunityPost>> postsNotifier =
      ValueNotifier<List<CommunityPost>>(_seedPosts);

  static final ValueNotifier<List<GymChallenge>> challengesNotifier =
      ValueNotifier<List<GymChallenge>>(_seedChallenges);

  static final ValueNotifier<String> activeLeaderboardTabNotifier =
      ValueNotifier<String>('Steps');

  static bool _initialized = false;

  static bool _resolveIsAdmin() {
    if (UserProfileService.currentProfile.isAdmin) return true;
    try {
      return AuthService.isAdmin;
    } catch (_) {
      return false;
    }
  }

  static bool _resolveIsTrainer() {
    if (_resolveIsAdmin()) return false;
    if (UserProfileService.currentProfile.isTrainer) return true;
    try {
      return AuthService.isTrainer;
    } catch (_) {
      return false;
    }
  }

  static String _resolveActorName({required bool isTrainer}) {
    final profileName = UserProfileService.currentProfile.fullName.trim();
    var name = profileName;
    if (name.isEmpty) {
      try {
        name = AuthService.displayName;
      } catch (_) {
        name = isTrainer ? 'Coach Georgia Miller' : 'Anagh Sanil';
      }
    }
    if (isTrainer && !name.toLowerCase().startsWith('coach')) {
      return 'Coach $name';
    }
    return name;
  }

  static String _resolveActorAvatar({required bool isTrainer}) {
    return isTrainer
        ? ProfileImageService.coachAvatarNotifier.value
        : ProfileImageService.avatarNotifier.value;
  }

  /// Export snapshot for cross-device / cross-tab realtime sync
  static Map<String, dynamic> exportStateMap() {
    return {
      'posts': postsNotifier.value.map((p) {
        final json = p.toJson();
        final av = json['author_avatar'] as String?;
        if (av != null && av.startsWith('data:image') && av.length > 20000) {
          json['author_avatar'] = ProfileImageService.defaultAvatar;
        }
        return json;
      }).toList(),
      'challenges': challengesNotifier.value.map((c) => c.toJson()).toList(),
    };
  }

  /// Import snapshot received from peer device or browser tab
  static Future<void> importStateMap(dynamic data) async {
    if (data is Map) {
      var postsChanged = false;
      final rawPosts = data['posts'];
      if (rawPosts is List) {
        final incoming = <CommunityPost>[];
        for (final item in rawPosts) {
          if (item is Map) {
            try {
              incoming.add(
                CommunityPost.fromJson(Map<String, dynamic>.from(item)),
              );
            } catch (_) {}
          }
        }
        if (incoming.isNotEmpty) {
          final merged = _mergePosts(postsNotifier.value, incoming);
          postsNotifier.value = merged;
          postsChanged = true;
        }
      }

      final rawChallenges = data['challenges'];
      if (rawChallenges is List) {
        final incomingChallenges = <GymChallenge>[];
        for (final item in rawChallenges) {
          if (item is Map) {
            try {
              incomingChallenges.add(
                GymChallenge.fromJson(Map<String, dynamic>.from(item)),
              );
            } catch (_) {}
          }
        }
        if (incomingChallenges.isNotEmpty) {
          challengesNotifier.value = incomingChallenges;
        }
      }

      if (postsChanged) {
        await _persistToPrefs(broadcast: false);
        return;
      }
    }
    await _loadFromPrefs();
  }

  static List<CommunityPost> _mergePosts(
    List<CommunityPost> current,
    List<CommunityPost> incoming,
  ) {
    final byId = <String, CommunityPost>{};
    for (final p in current) {
      byId[p.id] = p;
    }
    for (final inc in incoming) {
      final existing = byId[inc.id];
      if (existing == null) {
        byId[inc.id] = inc;
      } else {
        // Keep whichever version has more comments or latest engagement
        final mergedComments = <String, PostComment>{
          for (final c in existing.comments) c.id: c,
          for (final c in inc.comments) c.id: c,
        }.values.toList()
          ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

        byId[inc.id] = inc.copyWith(
          likesCount: inc.likesCount >= existing.likesCount
              ? inc.likesCount
              : existing.likesCount,
          isLikedByMe: existing.isLikedByMe || inc.isLikedByMe,
          comments: mergedComments,
        );
      }
    }
    final result = byId.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return result;
  }

  /// Initialize community feed from local storage + remote sync
  static Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    await _loadFromPrefs();

    GymSyncService.registerModule(
      key: 'community',
      exporter: exportStateMap,
      importer: importStateMap,
    );
    GymSyncService.registerHandler(_loadFromPrefs);

    // Best-effort remote cloud fetch
    fetchCloudPosts();
  }

  /// Reloads posts from local storage and cloud so any profile sees latest posts.
  static Future<void> refresh() async {
    await _loadFromPrefs();
    await fetchCloudPosts();
  }

  static Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final rawPosts = prefs.getString(_postsStorageKey);
      if (rawPosts != null && rawPosts.isNotEmpty) {
        final decoded = jsonDecode(rawPosts);
        if (decoded is List) {
          final loaded = decoded
              .whereType<Map>()
              .map((m) => CommunityPost.fromJson(Map<String, dynamic>.from(m)))
              .toList();
          if (loaded.isNotEmpty) {
            postsNotifier.value = _mergePosts(postsNotifier.value, loaded);
          }
        }
      }

      final rawChallenges = prefs.getString(_challengesStorageKey);
      if (rawChallenges != null && rawChallenges.isNotEmpty) {
        final decoded = jsonDecode(rawChallenges);
        if (decoded is List) {
          final loaded = decoded
              .whereType<Map>()
              .map((m) => GymChallenge.fromJson(Map<String, dynamic>.from(m)))
              .toList();
          if (loaded.isNotEmpty) {
            challengesNotifier.value = loaded;
          }
        }
      }
    } catch (e) {
      debugPrint('CommunityService._loadFromPrefs error: $e');
    }
  }

  static Future<void> _persistToPrefs({
    bool broadcast = true,
    String reason = 'community_updated',
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _postsStorageKey,
        jsonEncode(postsNotifier.value.map((p) => p.toJson()).toList()),
      );
      await prefs.setString(
        _challengesStorageKey,
        jsonEncode(challengesNotifier.value.map((c) => c.toJson()).toList()),
      );
    } catch (e) {
      debugPrint('CommunityService._persistToPrefs error: $e');
    }
    if (broadcast) {
      await GymSyncService.broadcast(reason);
    }
  }

  static Future<void> fetchCloudPosts() async {
    try {
      final client = Supabase.instance.client;
      final data = await client
          .from('community_posts')
          .select()
          .order('timestamp', ascending: false)
          .timeout(const Duration(seconds: 3));
      if (data.isNotEmpty) {
        final remote = data
            .map((m) => CommunityPost.fromJson(Map<String, dynamic>.from(m)))
            .toList();
        postsNotifier.value = _mergePosts(postsNotifier.value, remote);
        await _persistToPrefs(broadcast: false);
      }
    } catch (_) {
      // Optional cloud table; local + GymSyncService realtime sync remains authoritative.
    }
  }

  static Future<void> _syncPostToCloud(CommunityPost post) async {
    try {
      await Supabase.instance.client
          .from('community_posts')
          .upsert(post.toJson())
          .timeout(const Duration(seconds: 3));
    } catch (_) {}
  }

  /// Toggle Like/Kudos on a post
  static Future<void> toggleLike(String postId) async {
    final current = List<CommunityPost>.from(postsNotifier.value);
    final index = current.indexWhere((p) => p.id == postId);
    if (index == -1) return;

    final post = current[index];
    final wasLiked = post.isLikedByMe;

    final updated = post.copyWith(
      isLikedByMe: !wasLiked,
      likesCount:
          wasLiked ? (post.likesCount - 1).clamp(0, 9999) : post.likesCount + 1,
    );
    current[index] = updated;

    postsNotifier.value = current;
    await _persistToPrefs(reason: 'community_like_toggled');
    _syncPostToCloud(updated);
  }

  /// Add a comment to a post
  static Future<void> addComment(String postId, String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;

    final current = List<CommunityPost>.from(postsNotifier.value);
    final index = current.indexWhere((p) => p.id == postId);
    if (index == -1) return;

    final isAdmin = _resolveIsAdmin();
    final isTrainer = !isAdmin && _resolveIsTrainer();
    final post = current[index];
    final comment = PostComment(
      id: 'cmt_${DateTime.now().millisecondsSinceEpoch}',
      authorName: isAdmin ? 'Unit 45 Admin' : _resolveActorName(isTrainer: isTrainer),
      authorAvatar: _resolveActorAvatar(isTrainer: isTrainer),
      text: clean,
      timestamp: DateTime.now(),
    );

    final updatedComments = List<PostComment>.from(post.comments)..add(comment);
    final updatedPost = post.copyWith(comments: updatedComments);
    current[index] = updatedPost;
    postsNotifier.value = current;
    await _persistToPrefs(reason: 'community_comment_added');
    _syncPostToCloud(updatedPost);
  }

  /// Create a new Community post from current user (member, trainer, or admin)
  static Future<void> createPost({
    required String content,
    String postType = 'general',
    Map<String, String>? stats,
    String? imageUrl,
    String? authorNameOverride,
    String? authorBadgeOverride,
    String? authorAvatarOverride,
  }) async {
    final clean = content.trim();
    if (clean.isEmpty) return;

    final isAdmin = _resolveIsAdmin();
    final isTrainer = !isAdmin && _resolveIsTrainer();
    final newPost = CommunityPost(
      id: 'post_${DateTime.now().millisecondsSinceEpoch}',
      authorName: authorNameOverride ??
          (isAdmin ? 'Unit 45 Admin' : _resolveActorName(isTrainer: isTrainer)),
      authorAvatar: authorAvatarOverride ?? _resolveActorAvatar(isTrainer: isTrainer),
      authorBadge: authorBadgeOverride ??
          (isAdmin
              ? 'Club Owner · Admin'
              : (isTrainer ? 'Certified Coach' : 'Member')),
      postType: postType,
      content: clean,
      imageUrl: imageUrl,
      stats: stats,
      timestamp: DateTime.now(),
      likesCount: 1,
      isLikedByMe: true,
      comments: const [],
    );

    postsNotifier.value = [newPost, ...postsNotifier.value];
    await _persistToPrefs(reason: 'community_post_created');
    _syncPostToCloud(newPost);
  }

  /// Toggle join status for a challenge
  static Future<void> toggleJoinChallenge(String challengeId) async {
    final current = List<GymChallenge>.from(challengesNotifier.value);
    final index = current.indexWhere((c) => c.id == challengeId);
    if (index == -1) return;

    final c = current[index];
    final willJoin = !c.isJoined;

    current[index] = c.copyWith(
      isJoined: willJoin,
      participantsCount: willJoin
          ? c.participantsCount + 1
          : (c.participantsCount - 1).clamp(0, 9999),
    );

    challengesNotifier.value = current;
    await _persistToPrefs(reason: 'community_challenge_updated');
  }

  /// Reset initialization/caches cleanly for testing
  static Future<void> resetForTest() async {
    _initialized = false;
    postsNotifier.value = List<CommunityPost>.from(_seedPosts);
    challengesNotifier.value = List<GymChallenge>.from(_seedChallenges);
  }

  /// Get leaderboard entries for active metric
  static List<LeaderboardEntry> getLeaderboard(String category) {
    final isTrainer = _resolveIsTrainer();
    final userName = _resolveActorName(isTrainer: isTrainer);
    final userAvatar = _resolveActorAvatar(isTrainer: isTrainer);

    if (category == 'Volume') {
      return [
        const LeaderboardEntry(
          rank: 1,
          name: 'Dave Morrison',
          avatar:
              'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=400&q=80',
          valueText: '42,850 kg',
          subtitle: 'Heavy Push/Pull Split',
          badgeText: '🥇 Gold Tier',
        ),
        const LeaderboardEntry(
          rank: 2,
          name: 'Coach Georgia',
          avatar:
              'https://images.unsplash.com/photo-1594381898411-846e7d193883?auto=format&fit=crop&w=400&q=80',
          valueText: '38,200 kg',
          subtitle: 'Barbell Hypertrophy',
          badgeText: '🥈 Silver Tier',
        ),
        const LeaderboardEntry(
          rank: 3,
          name: 'Marcus Vance',
          avatar:
              'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=400&q=80',
          valueText: '32,150 kg',
          subtitle: 'Deadlift & Squat PRs',
          badgeText: '🥉 Bronze Tier',
        ),
        LeaderboardEntry(
          rank: 4,
          name: userName,
          avatar: userAvatar,
          valueText: '26,400 kg',
          subtitle: 'Chest & Back Dominance',
          badgeText: 'Top 5%',
          isCurrentUser: true,
        ),
        const LeaderboardEntry(
          rank: 5,
          name: 'Elena Smith',
          avatar:
              'https://images.unsplash.com/photo-1518611012118-696072aa579a?auto=format&fit=crop&w=400&q=80',
          valueText: '21,900 kg',
          subtitle: 'Full Body Mobility',
          badgeText: 'Top 10%',
        ),
      ];
    } else if (category == 'Streak') {
      return [
        const LeaderboardEntry(
          rank: 1,
          name: 'Sarah Connor',
          avatar:
              'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=400&q=80',
          valueText: '42 Days',
          subtitle: 'Daily Gym Check-in',
          badgeText: '🥇 Unstoppable',
        ),
        LeaderboardEntry(
          rank: 2,
          name: userName,
          avatar: userAvatar,
          valueText: '21 Days',
          subtitle: 'Current Streak',
          badgeText: '🥈 Iron Will',
          isCurrentUser: true,
        ),
        const LeaderboardEntry(
          rank: 3,
          name: 'Vikram Nair',
          avatar:
              'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=400&q=80',
          valueText: '19 Days',
          subtitle: 'CrossFit Morning Crew',
          badgeText: '🥉 Consistent',
        ),
        const LeaderboardEntry(
          rank: 4,
          name: 'Alex Rivera',
          avatar:
              'https://images.unsplash.com/photo-1567013127542-490d757e51fc?auto=format&fit=crop&w=400&q=80',
          valueText: '16 Days',
          subtitle: 'HIIT & VO2 Conditioning',
          badgeText: 'Active Pro',
        ),
      ];
    } else {
      // Steps
      return [
        const LeaderboardEntry(
          rank: 1,
          name: 'Rahul Sen',
          avatar:
              'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?auto=format&fit=crop&w=400&q=80',
          valueText: '18,450 steps/d',
          subtitle: 'Walking 13.8 km/day',
          badgeText: '🥇 Step Master',
        ),
        const LeaderboardEntry(
          rank: 2,
          name: 'Priya Kapoor',
          avatar:
              'https://images.unsplash.com/photo-1517841905240-472988babdf9?auto=format&fit=crop&w=400&q=80',
          valueText: '15,200 steps/d',
          subtitle: 'Early Bird Runner',
          badgeText: '🥈 Silver Runner',
        ),
        const LeaderboardEntry(
          rank: 3,
          name: 'Coach Marcus',
          avatar:
              'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=400&q=80',
          valueText: '13,100 steps/d',
          subtitle: 'Cycling + Pedometer',
          badgeText: '🥉 Bronze Walker',
        ),
        LeaderboardEntry(
          rank: 4,
          name: userName,
          avatar: userAvatar,
          valueText: '8,420 steps/d',
          subtitle: 'Google Fit Synced',
          badgeText: 'Top 15%',
          isCurrentUser: true,
        ),
        const LeaderboardEntry(
          rank: 5,
          name: 'Kavita Joshi',
          avatar:
              'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?auto=format&fit=crop&w=400&q=80',
          valueText: '7,890 steps/d',
          subtitle: 'Treadmill Incline Walker',
          badgeText: 'Active',
        ),
      ];
    }
  }

  // Pre-seeded Gym Social Feed
  static final List<CommunityPost> _seedPosts = [
    CommunityPost(
      id: 'post_1',
      authorName: 'Coach Georgia',
      authorAvatar:
          'https://images.unsplash.com/photo-1594381898411-846e7d193883?auto=format&fit=crop&w=400&q=80',
      authorBadge: 'Certified Coach',
      postType: 'workout',
      content:
          'Incredible energy on the squat racks this morning! A quick coaching tip for everyone training legs today: create floor spread pressure through your feet and lock your lats before initiating depth. Form over ego, always! 🏋️‍♀️🔥',
      imageUrl:
          'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?auto=format&fit=crop&w=800&q=80',
      stats: {
        'Focus': 'Barbell Squat Form',
        'Intensity': 'High',
        'Studio': 'Unit 45 Main Floor',
      },
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      likesCount: 28,
      isLikedByMe: true,
      comments: [
        PostComment(
          id: 'c1',
          authorName: 'Dave Morrison',
          authorAvatar:
              'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=400&q=80',
          text: 'That cue helped fix my butt wink completely Georgia! Thanks!',
          timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 40)),
        ),
        PostComment(
          id: 'c2',
          authorName: 'Priya Kapoor',
          authorAvatar:
              'https://images.unsplash.com/photo-1517841905240-472988babdf9?auto=format&fit=crop&w=400&q=80',
          text: 'Legs are burning already just reading this 🔥',
          timestamp: DateTime.now().subtract(const Duration(minutes: 55)),
        ),
      ],
    ),
    CommunityPost(
      id: 'post_2',
      authorName: 'Dave Morrison',
      authorAvatar:
          'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=400&q=80',
      authorBadge: 'Elite Member',
      postType: 'pr',
      content:
          'NEW PR UNLOCKED! 💥 Pulled 180 kg on conventional deadlift today! Shoutout to the morning crew for hyping me up on the final lockout. Unit 45 culture is unmatched.',
      stats: {
        'New PR': '180 kg Deadlift',
        'Volume': '14,250 kg',
        'Duration': '62 min',
      },
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      likesCount: 44,
      isLikedByMe: false,
      comments: [
        PostComment(
          id: 'c3',
          authorName: 'Coach Georgia',
          authorAvatar:
              'https://images.unsplash.com/photo-1594381898411-846e7d193883?auto=format&fit=crop&w=400&q=80',
          text: 'Proud of you Dave! Your brace was rock solid.',
          timestamp: DateTime.now().subtract(const Duration(hours: 4)),
        ),
      ],
    ),
    CommunityPost(
      id: 'post_3',
      authorName: 'Elena Smith',
      authorAvatar:
          'https://images.unsplash.com/photo-1518611012118-696072aa579a?auto=format&fit=crop&w=400&q=80',
      authorBadge: 'Mobility Specialist',
      postType: 'photo',
      content:
          'Post-workout hip & spine flow 🧘‍♀️ Don’t forget that recovery is when your muscles actually rebuild. 15 minutes of deep pigeon pose and cat-cow after heavy lifting will change your game.',
      imageUrl:
          'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?auto=format&fit=crop&w=800&q=80',
      stats: {
        'Class': 'Power Yoga & Mobility',
        'Duration': '45 min',
        'Calories': '320 kcal',
      },
      timestamp: DateTime.now().subtract(const Duration(hours: 8)),
      likesCount: 31,
      isLikedByMe: false,
      comments: [],
    ),
  ];

  // Pre-seeded Gym Challenges
  static final List<GymChallenge> _seedChallenges = [
    const GymChallenge(
      id: 'ch_1',
      title: 'November 100K Steps Challenge',
      category: 'Steps',
      description:
          'Hit 100,000 steps this month! Walk, run, or take the stairs. Your daily Google Fit steps sync automatically.',
      rewardBadge: '🏆 Century Strider Badge',
      participantsCount: 168,
      daysLeft: 11,
      progressPercent: 0.64,
      targetText: '64,280 / 100,000 steps',
      isJoined: true,
      bannerImageUrl:
          'https://images.unsplash.com/photo-1476480862126-209bfaa8edc8?auto=format&fit=crop&w=800&q=80',
    ),
    const GymChallenge(
      id: 'ch_2',
      title: '21-Day Workout Consistency Quest',
      category: 'Workouts',
      description:
          'Log at least 4 workouts every week for 3 straight weeks. Build an unbreakable training discipline.',
      rewardBadge: '⚡ Iron Titan Badge',
      participantsCount: 215,
      daysLeft: 7,
      progressPercent: 0.76,
      targetText: '16 / 21 sessions logged',
      isJoined: true,
      bannerImageUrl:
          'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?auto=format&fit=crop&w=800&q=80',
    ),
    const GymChallenge(
      id: 'ch_3',
      title: '50,000 KG Hypertrophy Volume Blitz',
      category: 'Strength',
      description:
          'Accumulate 50,000 kg total training volume across compound lifts (Bench, Squat, Deadlift, Rows).',
      rewardBadge: '🦍 Heavyweight Champion',
      participantsCount: 94,
      daysLeft: 18,
      progressPercent: 0.42,
      targetText: '21,000 / 50,000 kg',
      isJoined: false,
      bannerImageUrl:
          'https://images.unsplash.com/photo-1581009146145-b5ef050c2e1e?auto=format&fit=crop&w=800&q=80',
    ),
  ];
}
