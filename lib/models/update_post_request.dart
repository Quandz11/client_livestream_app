class UpdatePostRequest {
  final String? caption;
  final List<String>? mediaUrls;
  final String? location;
  final List<String>? tags;
  final bool? isPublic;

  UpdatePostRequest({
    this.caption,
    this.mediaUrls,
    this.location,
    this.tags,
    this.isPublic,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    
    if (caption != null) data['caption'] = caption;
    if (mediaUrls != null) data['mediaUrls'] = mediaUrls;
    if (location != null) data['location'] = location;
    if (tags != null) data['tags'] = tags;
    if (isPublic != null) data['isPublic'] = isPublic;
    
    return data;
  }

  factory UpdatePostRequest.fromJson(Map<String, dynamic> json) {
    return UpdatePostRequest(
      caption: json['caption'],
      mediaUrls: json['mediaUrls'] != null 
          ? List<String>.from(json['mediaUrls']) 
          : null,
      location: json['location'],
      tags: json['tags'] != null 
          ? List<String>.from(json['tags']) 
          : null,
      isPublic: json['isPublic'],
    );
  }
}
