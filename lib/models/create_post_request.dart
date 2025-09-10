class CreatePostRequest {
  final String? caption;
  final List<String> mediaUrls;
  final String? location;
  final List<String> tags;
  final bool isPublic;

  CreatePostRequest({
    this.caption,
    this.mediaUrls = const [],
    this.location,
    this.tags = const [],
    this.isPublic = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'caption': caption,
      'mediaUrls': mediaUrls,
      'location': location,
      'tags': tags,
      'isPublic': isPublic,
    };
  }

  factory CreatePostRequest.fromJson(Map<String, dynamic> json) {
    return CreatePostRequest(
      caption: json['caption'],
      mediaUrls: List<String>.from(json['mediaUrls'] ?? []),
      location: json['location'],
      tags: List<String>.from(json['tags'] ?? []),
      isPublic: json['isPublic'] ?? true,
    );
  }
}
