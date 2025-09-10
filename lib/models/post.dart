class Post {
  final int id;
  final UserSummary user;
  final String? caption;
  final List<String> mediaUrls;
  final String? location;
  final List<String> tags;
  final int likeCount;
  final int commentCount;
  final int shareCount;
  final bool isPublic;
  final bool isLiked;
  final bool isShared;
  final DateTime createdAt;
  final DateTime updatedAt;

  Post({
    required this.id,
    required this.user,
    this.caption,
    required this.mediaUrls,
    this.location,
    required this.tags,
    required this.likeCount,
    required this.commentCount,
    required this.shareCount,
    required this.isPublic,
    required this.isLiked,
    required this.isShared,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      user: UserSummary.fromJson(json['user']),
      caption: json['caption'],
      mediaUrls: List<String>.from(json['mediaUrls'] ?? []),
      location: json['locations'], // Note: backend returns 'locations' not 'location'
      tags: List<String>.from(json['tags'] ?? []),
      likeCount: json['likeCount'] ?? 0,
      commentCount: json['commentCount'] ?? 0,
      shareCount: json['shareCount'] ?? 0,
      isPublic: json['isPublic'] ?? true,
      isLiked: json['isLiked'] ?? false,
      isShared: json['isShared'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user': user.toJson(),
      'caption': caption,
      'mediaUrls': mediaUrls,
      'locations': location,
      'tags': tags,
      'likeCount': likeCount,
      'commentCount': commentCount,
      'shareCount': shareCount,
      'isPublic': isPublic,
      'isLiked': isLiked,
      'isShared': isShared,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Post copyWith({
    int? id,
    UserSummary? user,
    String? caption,
    List<String>? mediaUrls,
    String? location,
    List<String>? tags,
    int? likeCount,
    int? commentCount,
    int? shareCount,
    bool? isPublic,
    bool? isLiked,
    bool? isShared,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Post(
      id: id ?? this.id,
      user: user ?? this.user,
      caption: caption ?? this.caption,
      mediaUrls: mediaUrls ?? this.mediaUrls,
      location: location ?? this.location,
      tags: tags ?? this.tags,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      shareCount: shareCount ?? this.shareCount,
      isPublic: isPublic ?? this.isPublic,
      isLiked: isLiked ?? this.isLiked,
      isShared: isShared ?? this.isShared,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class UserSummary {
  final int id;
  final String username;
  final String fullName;
  final String? avatarUrl;
  final bool isVerified;

  UserSummary({
    required this.id,
    required this.username,
    required this.fullName,
    this.avatarUrl,
    required this.isVerified,
  });

  factory UserSummary.fromJson(Map<String, dynamic> json) {
    return UserSummary(
      id: json['id'],
      username: json['username'],
      fullName: json['fullName'],
      avatarUrl: json['avatarUrl'],
      isVerified: json['isVerified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'fullName': fullName,
      'avatarUrl': avatarUrl,
      'isVerified': isVerified,
    };
  }
}

class Comment {
  final int id;
  final UserSummary user;
  final String content;
  final int likeCount;
  final bool isPinned;
  final bool isLiked;
  final DateTime createdAt;
  final List<Comment> replies;

  Comment({
    required this.id,
    required this.user,
    required this.content,
    this.likeCount = 0,
    this.isPinned = false,
    this.isLiked = false,
    required this.createdAt,
    this.replies = const [],
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'],
      user: UserSummary.fromJson(json['user']),
      content: json['content'],
      likeCount: json['likeCount'] ?? 0,
      isPinned: json['isPinned'] ?? false,
      isLiked: json['isLiked'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      replies: (json['replies'] as List<dynamic>?)
          ?.map((reply) => Comment.fromJson(reply))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user': user.toJson(),
      'content': content,
      'likeCount': likeCount,
      'isPinned': isPinned,
      'isLiked': isLiked,
      'createdAt': createdAt.toIso8601String(),
      'replies': replies.map((reply) => reply.toJson()).toList(),
    };
  }
}
