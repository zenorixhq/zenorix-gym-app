class PostComment {
  final String id;
  final String authorName;
  final String authorAvatar;
  final String text;
  final DateTime timestamp;

  const PostComment({
    required this.id,
    required this.authorName,
    required this.authorAvatar,
    required this.text,
    required this.timestamp,
  });

  factory PostComment.fromJson(Map<String, dynamic> json) {
    return PostComment(
      id: json['id'] as String,
      authorName: json['author_name'] as String,
      authorAvatar: json['author_avatar'] as String,
      text: json['text'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'author_name': authorName,
      'author_avatar': authorAvatar,
      'text': text,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

class CommunityPost {
  final String id;
  final String authorName;
  final String authorAvatar;
  final String authorBadge; // 'Coach', 'Elite Member', 'Pro Member', 'Member'
  final String postType; // 'workout', 'pr', 'photo', 'general'
  final String content;
  final String? imageUrl;
  final Map<String, String>? stats; // e.g. {'volume': '14,200 kg', 'duration': '52m', 'pr': '180kg Deadlift'}
  final DateTime timestamp;
  final int likesCount;
  final bool isLikedByMe;
  final List<PostComment> comments;

  const CommunityPost({
    required this.id,
    required this.authorName,
    required this.authorAvatar,
    required this.authorBadge,
    required this.postType,
    required this.content,
    this.imageUrl,
    this.stats,
    required this.timestamp,
    this.likesCount = 0,
    this.isLikedByMe = false,
    this.comments = const [],
  });

  CommunityPost copyWith({
    int? likesCount,
    bool? isLikedByMe,
    List<PostComment>? comments,
  }) {
    return CommunityPost(
      id: id,
      authorName: authorName,
      authorAvatar: authorAvatar,
      authorBadge: authorBadge,
      postType: postType,
      content: content,
      imageUrl: imageUrl,
      stats: stats,
      timestamp: timestamp,
      likesCount: likesCount ?? this.likesCount,
      isLikedByMe: isLikedByMe ?? this.isLikedByMe,
      comments: comments ?? this.comments,
    );
  }

  factory CommunityPost.fromJson(Map<String, dynamic> json) {
    final rawStats = json['stats'];
    Map<String, String>? parsedStats;
    if (rawStats is Map) {
      parsedStats = rawStats.map(
        (k, v) => MapEntry(k.toString(), v?.toString() ?? ''),
      );
    }

    final rawComments = json['comments'];
    final parsedComments = <PostComment>[];
    if (rawComments is List) {
      for (final c in rawComments) {
        if (c is Map) {
          try {
            parsedComments.add(
              PostComment.fromJson(Map<String, dynamic>.from(c)),
            );
          } catch (_) {}
        }
      }
    }

    return CommunityPost(
      id: json['id']?.toString() ?? 'post_${DateTime.now().millisecondsSinceEpoch}',
      authorName: json['author_name']?.toString() ?? 'Unit 45 Member',
      authorAvatar: json['author_avatar']?.toString() ?? '',
      authorBadge: json['author_badge']?.toString() ?? 'Member',
      postType: json['post_type']?.toString() ?? 'general',
      content: json['content']?.toString() ?? '',
      imageUrl: json['image_url']?.toString(),
      stats: parsedStats,
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now(),
      likesCount: (json['likes_count'] as num?)?.toInt() ?? 0,
      isLikedByMe: json['is_liked_by_me'] == true,
      comments: parsedComments,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'author_name': authorName,
      'author_avatar': authorAvatar,
      'author_badge': authorBadge,
      'post_type': postType,
      'content': content,
      'image_url': imageUrl,
      'stats': stats,
      'timestamp': timestamp.toIso8601String(),
      'likes_count': likesCount,
      'is_liked_by_me': isLikedByMe,
      'comments': comments.map((c) => c.toJson()).toList(),
    };
  }
}
