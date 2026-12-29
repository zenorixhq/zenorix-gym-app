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
        LeaderboardEntry(
          rank: 1,
          name: userName,
          avatar: userAvatar,
          valueText: '0 kg',
          subtitle: 'Current Volume',
          badgeText: 'Active',
          isCurrentUser: true,
        ),
      ];
    } else if (category == 'Streak') {
      return [
        LeaderboardEntry(
          rank: 1,
          name: userName,
          avatar: userAvatar,
          valueText: '0 Days',
          subtitle: 'Current Streak',
          badgeText: 'Active',
          isCurrentUser: true,
        ),
      ];
    } else {
      return [
        LeaderboardEntry(
          rank: 1,
          name: userName,
          avatar: userAvatar,
          valueText: '0 steps/d',
          subtitle: 'Daily Steps',
          badgeText: 'Active',
          isCurrentUser: true,
        ),
      ];
    }
  }

  // Gym Social Feed (populated from real posts)
  static final List<CommunityPost> _seedPosts = [];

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
