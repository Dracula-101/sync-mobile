import 'package:sync/shared/models/user_search_result.dart';

class CommentModel {
  final String commentId;
  final String postId;
  final String authorId;
  final String content;
  final int likes;
  final int dislikes;
  final int repliesCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isLiked;
  final UserSearchResult? author;

  const CommentModel({
    required this.commentId,
    required this.postId,
    required this.authorId,
    required this.content,
    required this.likes,
    required this.dislikes,
    required this.repliesCount,
    required this.createdAt,
    required this.updatedAt,
    required this.isLiked,
    this.author,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) => CommentModel(
        commentId: json['commentId'] as String? ?? json['_id'] as String? ?? '',
        postId: json['postId'] as String? ?? '',
        authorId: json['authorId'] as String? ?? '',
        content: json['content'] as String? ?? '',
        likes: json['likes'] as int? ?? 0,
        dislikes: json['dislikes'] as int? ?? 0,
        repliesCount: json['repliesCount'] as int? ?? 0,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
            DateTime.now(),
        isLiked: json['isLiked'] as bool? ?? false,
        author: json['author'] != null
            ? UserSearchResult.fromJson(json['author'] as Map<String, dynamic>)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'commentId': commentId,
        'postId': postId,
        'authorId': authorId,
        'content': content,
        'likes': likes,
        'dislikes': dislikes,
        'repliesCount': repliesCount,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'isLiked': isLiked,
        'author': author?.toJson(),
      };

  CommentModel copyWith({
    String? commentId,
    String? postId,
    String? authorId,
    String? content,
    int? likes,
    int? dislikes,
    int? repliesCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isLiked,
    UserSearchResult? author,
  }) =>
      CommentModel(
        commentId: commentId ?? this.commentId,
        postId: postId ?? this.postId,
        authorId: authorId ?? this.authorId,
        content: content ?? this.content,
        likes: likes ?? this.likes,
        dislikes: dislikes ?? this.dislikes,
        repliesCount: repliesCount ?? this.repliesCount,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        isLiked: isLiked ?? this.isLiked,
        author: author ?? this.author,
      );
}
