import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sync/core/errors/error_parser.dart';
import 'package:sync/core/network/api_endpoints.dart';
import 'package:sync/core/network/dio_client.dart';
import 'package:sync/shared/models/comment_model.dart';

class CommentRepository {
  CommentRepository(this._dio);
  final Dio _dio;

  List<CommentModel> _parseList(dynamic raw) {
    if (raw is List) {
      return raw
          .whereType<Map<String, dynamic>>()
          .map(CommentModel.fromJson)
          .toList();
    }
    return [];
  }

  dynamic _data(Response res) => res.data['data'] ?? res.data;

  Future<List<CommentModel>> getComments(String postId) async {
    try {
      final res = await _dio.get(ApiEndpoints.getPostComments(postId));
      return _parseList(_data(res));
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<CommentModel> createComment({
    required String postId,
    required String content,
  }) async {
    try {
      final res = await _dio.post(
        ApiEndpoints.createComment,
        data: {'post_id': postId, 'content': content},
      );
      return CommentModel.fromJson(_data(res) as Map<String, dynamic>);
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<CommentModel> editComment(String commentId, String content) async {
    try {
      final res = await _dio.post(
        ApiEndpoints.editComment(commentId),
        data: {'content': content},
      );
      return CommentModel.fromJson(_data(res) as Map<String, dynamic>);
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<void> deleteComment(String commentId) async {
    try {
      await _dio.post(ApiEndpoints.deleteComment(commentId));
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<List<CommentModel>> getReplies(String postId, String commentId) async {
    try {
      final res = await _dio.get(ApiEndpoints.getReplies(postId, commentId));
      return _parseList(_data(res));
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<CommentModel> createReply({
    required String postId,
    required String parentCommentId,
    required String content,
  }) async {
    try {
      final res = await _dio.post(
        ApiEndpoints.createReply,
        data: {
          'post_id': postId,
          'parent_comment_id': parentCommentId,
          'content': content,
        },
      );
      return CommentModel.fromJson(_data(res) as Map<String, dynamic>);
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<void> deleteReply(String replyId) async {
    try {
      await _dio.post(ApiEndpoints.deleteReply(replyId));
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<void> likeComment(String commentId) async {
    try {
      await _dio.post(ApiEndpoints.likeComment(commentId));
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<void> dislikeComment(String commentId) async {
    try {
      await _dio.post(ApiEndpoints.dislikeComment(commentId));
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<List<CommentModel>> getUserComments(String userId) async {
    try {
      final res = await _dio.get(ApiEndpoints.userComments(userId));
      return _parseList(_data(res));
    } catch (e) {
      throw parseError(e);
    }
  }
}

final commentRepositoryProvider = Provider<CommentRepository>((ref) {
  return CommentRepository(ref.watch(dioClientProvider).dio);
});
