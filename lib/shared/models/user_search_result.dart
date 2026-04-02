class UserSearchResult {
  final String userId;
  final String username;
  final String email;
  final String? avatar;
  final String? background;
  final String? status;
  final bool isFollowed;
  final bool isFollowing;
  final bool isBlocked;

  const UserSearchResult({
    required this.userId,
    required this.username,
    required this.email,
    this.avatar,
    this.background,
    this.status,
    required this.isFollowed,
    required this.isFollowing,
    required this.isBlocked,
  });

  factory UserSearchResult.fromJson(Map<String, dynamic> json) =>
      UserSearchResult(
        userId: json['userId'] as String? ?? json['_id'] as String? ?? '',
        username: json['username'] as String? ?? '',
        email: json['email'] as String? ?? '',
        avatar: json['avatar'] as String?,
        background: json['background'] as String?,
        status: json['status'] as String?,
        isFollowed: json['isFollowed'] as bool? ?? false,
        isFollowing: json['isFollowing'] as bool? ?? false,
        isBlocked: json['isBlocked'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'username': username,
        'email': email,
        'avatar': avatar,
        'background': background,
        'status': status,
        'isFollowed': isFollowed,
        'isFollowing': isFollowing,
        'isBlocked': isBlocked,
      };

  UserSearchResult copyWith({
    String? userId,
    String? username,
    String? email,
    String? avatar,
    String? background,
    String? status,
    bool? isFollowed,
    bool? isFollowing,
    bool? isBlocked,
  }) =>
      UserSearchResult(
        userId: userId ?? this.userId,
        username: username ?? this.username,
        email: email ?? this.email,
        avatar: avatar ?? this.avatar,
        background: background ?? this.background,
        status: status ?? this.status,
        isFollowed: isFollowed ?? this.isFollowed,
        isFollowing: isFollowing ?? this.isFollowing,
        isBlocked: isBlocked ?? this.isBlocked,
      );
}
