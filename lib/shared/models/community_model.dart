class CommunityModel {
  final String communityId;
  final String name;
  final String description;
  final List<String> tags;
  final int membersCount;
  final int postsCount;
  final String creatorId;
  final DateTime createdAt;
  final bool isJoined;
  final String? bannerUrl;

  const CommunityModel({
    required this.communityId,
    required this.name,
    required this.description,
    required this.tags,
    required this.membersCount,
    required this.postsCount,
    required this.creatorId,
    required this.createdAt,
    required this.isJoined,
    this.bannerUrl,
  });

  factory CommunityModel.fromJson(Map<String, dynamic> json) => CommunityModel(
        communityId:
            json['communityId'] as String? ?? json['_id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        tags: (json['tags'] as List?)?.map((e) => e.toString()).toList() ?? [],
        membersCount: json['membersCount'] as int? ?? 0,
        postsCount: json['postsCount'] as int? ?? 0,
        creatorId: json['creatorId'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        isJoined: json['isJoined'] as bool? ?? false,
        bannerUrl: json['bannerUrl'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'communityId': communityId,
        'name': name,
        'description': description,
        'tags': tags,
        'membersCount': membersCount,
        'postsCount': postsCount,
        'creatorId': creatorId,
        'createdAt': createdAt.toIso8601String(),
        'isJoined': isJoined,
        'bannerUrl': bannerUrl,
      };

  CommunityModel copyWith({
    String? communityId,
    String? name,
    String? description,
    List<String>? tags,
    int? membersCount,
    int? postsCount,
    String? creatorId,
    DateTime? createdAt,
    bool? isJoined,
    String? bannerUrl,
  }) =>
      CommunityModel(
        communityId: communityId ?? this.communityId,
        name: name ?? this.name,
        description: description ?? this.description,
        tags: tags ?? this.tags,
        membersCount: membersCount ?? this.membersCount,
        postsCount: postsCount ?? this.postsCount,
        creatorId: creatorId ?? this.creatorId,
        createdAt: createdAt ?? this.createdAt,
        isJoined: isJoined ?? this.isJoined,
        bannerUrl: bannerUrl ?? this.bannerUrl,
      );
}
