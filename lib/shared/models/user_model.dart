class AvatarPhoto {
  final String id;
  final String url;
  final int? width;
  final int? height;

  const AvatarPhoto({
    required this.id,
    required this.url,
    this.width,
    this.height,
  });

  factory AvatarPhoto.fromJson(Map<String, dynamic> json) => AvatarPhoto(
        id: json['id'] as String? ?? '',
        url: json['url'] as String? ?? '',
        width: json['width'] as int?,
        height: json['height'] as int?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'url': url,
        'width': width,
        'height': height,
      };

  AvatarPhoto copyWith({
    String? id,
    String? url,
    int? width,
    int? height,
  }) =>
      AvatarPhoto(
        id: id ?? this.id,
        url: url ?? this.url,
        width: width ?? this.width,
        height: height ?? this.height,
      );
}

class AvatarModel {
  final AvatarPhoto? profile;
  final AvatarPhoto? background;

  const AvatarModel({this.profile, this.background});

  factory AvatarModel.fromJson(Map<String, dynamic> json) => AvatarModel(
        profile: json['profile'] != null
            ? AvatarPhoto.fromJson(json['profile'] as Map<String, dynamic>)
            : null,
        background: json['background'] != null
            ? AvatarPhoto.fromJson(json['background'] as Map<String, dynamic>)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'profile': profile?.toJson(),
        'background': background?.toJson(),
      };

  AvatarModel copyWith({AvatarPhoto? profile, AvatarPhoto? background}) =>
      AvatarModel(
        profile: profile ?? this.profile,
        background: background ?? this.background,
      );
}

class SynergyModel {
  final int posts;
  final int comments;
  final int total;

  const SynergyModel({
    required this.posts,
    required this.comments,
    required this.total,
  });

  factory SynergyModel.fromJson(Map<String, dynamic> json) => SynergyModel(
        posts: json['posts'] as int? ?? 0,
        comments: json['comments'] as int? ?? 0,
        total: json['total'] as int? ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'posts': posts,
        'comments': comments,
        'total': total,
      };
}

class UserModel {
  final String userId;
  final String username;
  final String email;
  final String? bio;
  final bool verifiedEmail;
  final AvatarModel avatar;
  final SynergyModel synergy;
  final List<String> joinedWavelengths;
  final List<String> moderatorOf;
  final int follows;
  final int followers;

  const UserModel({
    required this.userId,
    required this.username,
    required this.email,
    this.bio,
    required this.verifiedEmail,
    required this.avatar,
    required this.synergy,
    required this.joinedWavelengths,
    required this.moderatorOf,
    required this.follows,
    required this.followers,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        userId: json['userId'] as String? ?? json['_id'] as String? ?? '',
        username: json['username'] as String? ?? '',
        email: json['email'] as String? ?? '',
        bio: json['bio'] as String?,
        verifiedEmail: json['verifiedEmail'] as bool? ?? false,
        avatar: json['avatar'] != null
            ? AvatarModel.fromJson(json['avatar'] as Map<String, dynamic>)
            : const AvatarModel(),
        synergy: json['synergy'] != null
            ? SynergyModel.fromJson(json['synergy'] as Map<String, dynamic>)
            : const SynergyModel(posts: 0, comments: 0, total: 0),
        joinedWavelengths: (json['joinedWavelengths'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        moderatorOf: (json['moderatorOf'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        follows: json['follows'] as int? ?? 0,
        followers: json['followers'] as int? ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'username': username,
        'email': email,
        'bio': bio,
        'verifiedEmail': verifiedEmail,
        'avatar': avatar.toJson(),
        'synergy': synergy.toJson(),
        'joinedWavelengths': joinedWavelengths,
        'moderatorOf': moderatorOf,
        'follows': follows,
        'followers': followers,
      };

  UserModel copyWith({
    String? userId,
    String? username,
    String? email,
    String? bio,
    bool? verifiedEmail,
    AvatarModel? avatar,
    SynergyModel? synergy,
    List<String>? joinedWavelengths,
    List<String>? moderatorOf,
    int? follows,
    int? followers,
  }) =>
      UserModel(
        userId: userId ?? this.userId,
        username: username ?? this.username,
        email: email ?? this.email,
        bio: bio ?? this.bio,
        verifiedEmail: verifiedEmail ?? this.verifiedEmail,
        avatar: avatar ?? this.avatar,
        synergy: synergy ?? this.synergy,
        joinedWavelengths: joinedWavelengths ?? this.joinedWavelengths,
        moderatorOf: moderatorOf ?? this.moderatorOf,
        follows: follows ?? this.follows,
        followers: followers ?? this.followers,
      );
}
