class PostModel {
  final String postId;
  final String content;
  final List<String> media;
  final String authorId;
  final String? communityId;
  final int likes;
  final int dislikes;
  final int saves;
  final int shares;
  final int commentsCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isLiked;
  final bool isSaved;
  final String? authorUsername;
  final String? authorAvatarUrl;

  const PostModel({
    required this.postId,
    required this.content,
    required this.media,
    required this.authorId,
    this.communityId,
    required this.likes,
    required this.dislikes,
    required this.saves,
    required this.shares,
    required this.commentsCount,
    required this.createdAt,
    required this.updatedAt,
    required this.isLiked,
    required this.isSaved,
    this.authorUsername,
    this.authorAvatarUrl,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    List<String> parseMedia(dynamic raw) {
      if (raw is List) return raw.map((e) => e.toString()).toList();
      return [];
    }

    return PostModel(
      postId: json['postId'] as String? ?? json['_id'] as String? ?? '',
      content: json['content'] as String? ?? '',
      media: parseMedia(json['media']),
      authorId: json['authorId'] as String? ?? '',
      communityId: json['communityId'] as String?,
      likes: json['likes'] as int? ?? 0,
      dislikes: json['dislikes'] as int? ?? 0,
      saves: json['saves'] as int? ?? 0,
      shares: json['shares'] as int? ?? 0,
      commentsCount: json['commentsCount'] as int? ?? 0,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
      isLiked: json['isLiked'] as bool? ?? false,
      isSaved: json['isSaved'] as bool? ?? false,
      authorUsername: json['authorUsername'] as String?,
      authorAvatarUrl: json['authorAvatarUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'postId': postId,
        'content': content,
        'media': media,
        'authorId': authorId,
        'communityId': communityId,
        'likes': likes,
        'dislikes': dislikes,
        'saves': saves,
        'shares': shares,
        'commentsCount': commentsCount,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'isLiked': isLiked,
        'isSaved': isSaved,
        'authorUsername': authorUsername,
        'authorAvatarUrl': authorAvatarUrl,
      };

  PostModel copyWith({
    String? postId,
    String? content,
    List<String>? media,
    String? authorId,
    String? communityId,
    int? likes,
    int? dislikes,
    int? saves,
    int? shares,
    int? commentsCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isLiked,
    bool? isSaved,
    String? authorUsername,
    String? authorAvatarUrl,
  }) =>
      PostModel(
        postId: postId ?? this.postId,
        content: content ?? this.content,
        media: media ?? this.media,
        authorId: authorId ?? this.authorId,
        communityId: communityId ?? this.communityId,
        likes: likes ?? this.likes,
        dislikes: dislikes ?? this.dislikes,
        saves: saves ?? this.saves,
        shares: shares ?? this.shares,
        commentsCount: commentsCount ?? this.commentsCount,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        isLiked: isLiked ?? this.isLiked,
        isSaved: isSaved ?? this.isSaved,
        authorUsername: authorUsername ?? this.authorUsername,
        authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
      );
}
