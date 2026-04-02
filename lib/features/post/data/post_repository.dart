import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sync/core/errors/error_parser.dart';
import 'package:sync/core/network/api_endpoints.dart';
import 'package:sync/core/network/dio_client.dart';
import 'package:sync/shared/models/post_model.dart';

class PostRepository {
  PostRepository(this._client);

  final DioClient _client;
  Dio get _dio => _client.dio;

  dynamic _data(Response res) => res.data['data'] ?? res.data;

  List<PostModel> _parseList(dynamic raw) {
    if (raw is List) {
      return raw
          .whereType<Map<String, dynamic>>()
          .map(PostModel.fromJson)
          .toList();
    }
    return [];
  }

  Future<PostModel> getPost(String postId) async {
    try {
      final res = await _dio.get(ApiEndpoints.getPost(postId));
      return PostModel.fromJson(_data(res) as Map<String, dynamic>);
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<List<PostModel>> getUserPosts({int page = 1, int limit = 10}) async {
    try {
      final res = await _dio.get(
        ApiEndpoints.getUserPosts,
        queryParameters: {'page': page, 'limit': limit},
      );
      return _parseList(_data(res));
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<List<PostModel>> getCommunityPosts(
    String communityId, {
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final res = await _dio.get(
        ApiEndpoints.getCommunityPosts(communityId),
        queryParameters: {'page': page, 'limit': limit},
      );
      return _parseList(_data(res));
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<PostModel> createPost({
    required String content,
    List<File>? media,
    String? communityId,
    List<String> tags = const [],
  }) async {
    try {
      final formData = FormData.fromMap({
        'content': content,
        if (communityId != null) 'community_id': communityId,
        if (tags.isNotEmpty) 'tags': tags,
        if (media != null)
          'media': await Future.wait(
            media.map((f) async => MultipartFile.fromFile(f.path)),
          ),
      });
      final res = await _dio.post(ApiEndpoints.createPost, data: formData);
      return PostModel.fromJson(_data(res) as Map<String, dynamic>);
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<PostModel> editPost(
    String postId, {
    required String content,
  }) async {
    try {
      final formData = FormData.fromMap({'content': content});
      final res = await _dio.post(
        ApiEndpoints.editPost(postId),
        data: formData,
      );
      return PostModel.fromJson(_data(res) as Map<String, dynamic>);
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<void> likePost(String postId) async {
    try {
      await _dio.post(ApiEndpoints.likePost(postId));
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<void> dislikePost(String postId) async {
    try {
      await _dio.post(ApiEndpoints.dislikePost(postId));
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<void> savePost(String postId) async {
    try {
      await _dio.post(ApiEndpoints.savePost(postId));
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<void> sharePost(String postId) async {
    try {
      await _dio.post(ApiEndpoints.sharePost(postId));
    } catch (e) {
      throw parseError(e);
    }
  }
}

final postRepositoryProvider = Provider<PostRepository>((ref) {
  final client = ref.watch(dioClientProvider);
  return PostRepository(client);
});
