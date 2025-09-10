class UpdateProfileRequest {
  final String? fullName;
  final String? bio;
  final String? avatarUrl;
  final Map<String, String>? socialLinks;
  final bool? isPrivate;
  final bool? allowDirectMessages;
  final bool? showOnlineStatus;
  final bool? emailNotifications;
  final bool? pushNotifications;
  final bool? liveNotifications;
  final bool? followNotifications;
  final bool? messageNotifications;

  UpdateProfileRequest({
    this.fullName,
    this.bio,
    this.avatarUrl,
    this.socialLinks,
    this.isPrivate,
    this.allowDirectMessages,
    this.showOnlineStatus,
    this.emailNotifications,
    this.pushNotifications,
    this.liveNotifications,
    this.followNotifications,
    this.messageNotifications,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    
    if (fullName != null) data['fullName'] = fullName;
    if (bio != null) data['bio'] = bio;
    if (avatarUrl != null) data['avatarUrl'] = avatarUrl;
    if (socialLinks != null) data['socialLinks'] = socialLinks;
    if (isPrivate != null) data['isPrivate'] = isPrivate;
    if (allowDirectMessages != null) data['allowDirectMessages'] = allowDirectMessages;
    if (showOnlineStatus != null) data['showOnlineStatus'] = showOnlineStatus;
    if (emailNotifications != null) data['emailNotifications'] = emailNotifications;
    if (pushNotifications != null) data['pushNotifications'] = pushNotifications;
    if (liveNotifications != null) data['liveNotifications'] = liveNotifications;
    if (followNotifications != null) data['followNotifications'] = followNotifications;
    if (messageNotifications != null) data['messageNotifications'] = messageNotifications;
    
    return data;
  }
}
