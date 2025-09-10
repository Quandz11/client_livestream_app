class User {
  final int id;
  final String username;
  final String email;
  final String fullName;
  final String? avatarUrl;
  final String? bio;
  final double balance;
  final bool isVerified;
  final bool isEmailVerified;
  final bool isOnline;
  final DateTime? lastSeen;
  final Map<String, String>? socialLinks;
  final String status;
  final int followersCount;
  final int followingCount;
  final DateTime createdAt;
  final DateTime? updatedAt;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.fullName,
    this.avatarUrl,
    this.bio,
    required this.balance,
    required this.isVerified,
    required this.isEmailVerified,
    required this.isOnline,
    this.lastSeen,
    this.socialLinks,
    required this.status,
    required this.followersCount,
    required this.followingCount,
    required this.createdAt,
    this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      username: json['username'],
      email: json['email'],
      fullName: json['fullName'],
      avatarUrl: json['avatarUrl'],
      bio: json['bio'],
      balance: (json['balance'] ?? 0).toDouble(),
      isVerified: json['isVerified'] ?? false,
      isEmailVerified: json['isEmailVerified'] ?? false,
      isOnline: json['isOnline'] ?? false,
      lastSeen: json['lastSeen'] != null ? DateTime.parse(json['lastSeen']) : null,
      socialLinks: json['socialLinks'] != null ? Map<String, String>.from(json['socialLinks']) : null,
      status: json['status'] ?? 'ACTIVE',
      followersCount: json['followersCount'] ?? 0,
      followingCount: json['followingCount'] ?? 0,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'fullName': fullName,
      'avatarUrl': avatarUrl,
      'bio': bio,
      'balance': balance,
      'isVerified': isVerified,
      'isEmailVerified': isEmailVerified,
      'isOnline': isOnline,
      'lastSeen': lastSeen?.toIso8601String(),
      'socialLinks': socialLinks,
      'status': status,
      'followersCount': followersCount,
      'followingCount': followingCount,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  User copyWith({
    int? id,
    String? username,
    String? email,
    String? fullName,
    String? avatarUrl,
    String? bio,
    double? balance,
    bool? isVerified,
    bool? isEmailVerified,
    bool? isOnline,
    DateTime? lastSeen,
    Map<String, String>? socialLinks,
    String? status,
    int? followersCount,
    int? followingCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      balance: balance ?? this.balance,
      isVerified: isVerified ?? this.isVerified,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      socialLinks: socialLinks ?? this.socialLinks,
      status: status ?? this.status,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
