import 'post.dart';

class PostDetail {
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
  final List<Comment> comments;
  final DateTime createdAt;
  final DateTime updatedAt;

  PostDetail({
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
    required this.comments,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PostDetail.fromJson(Map<String, dynamic> json) {
    return PostDetail(
      id: json['id'],
      user: UserSummary.fromJson(json['user']),
      caption: json['caption'],
      mediaUrls: List<String>.from(json['mediaUrls'] ?? []),
      location: json['location'],
      tags: List<String>.from(json['tags'] ?? []),
      likeCount: json['likeCount'] ?? 0,
      commentCount: json['commentCount'] ?? 0,
      shareCount: json['shareCount'] ?? 0,
      isPublic: json['isPublic'] ?? true,
      isLiked: json['isLiked'] ?? false,
      isShared: json['isShared'] ?? false,
      comments: (json['comments'] as List<dynamic>?)
              ?.map((item) => Comment.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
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
      'location': location,
      'tags': tags,
      'likeCount': likeCount,
      'commentCount': commentCount,
      'shareCount': shareCount,
      'isPublic': isPublic,
      'isLiked': isLiked,
      'isShared': isShared,
      'comments': comments.map((c) => c.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  PostDetail copyWith({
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
    List<Comment>? comments,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PostDetail(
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
      comments: comments ?? this.comments,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Convert PostDetail to Post for compatibility
  Post toPost() {
    return Post(
      id: id,
      user: user,
      caption: caption,
      mediaUrls: mediaUrls,
      location: location,
      tags: tags,
      likeCount: likeCount,
      commentCount: commentCount,
      shareCount: shareCount,
      isPublic: isPublic,
      isLiked: isLiked,
      isShared: isShared,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
