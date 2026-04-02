import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sync/core/errors/error_parser.dart';
import 'package:sync/core/network/api_endpoints.dart';
import 'package:sync/core/network/dio_client.dart';
import 'package:sync/shared/models/comment_model.dart';
import 'package:sync/shared/models/community_model.dart';
import 'package:sync/shared/models/post_model.dart';
import 'package:sync/shared/models/user_model.dart';
import 'package:sync/shared/models/user_search_result.dart';

class ProfileRepository {
  ProfileRepository(this._dio);
  final Dio _dio;

  dynamic _data(Response res) => res.data['data'] ?? res.data;

  Future<UserModel> getMe() async {
    try {
      final res = await _dio.get(ApiEndpoints.me);
      return UserModel.fromJson(_data(res) as Map<String, dynamic>);
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<UserSearchResult> getUserById(String userId) async {
    try {
      final res = await _dio.get(ApiEndpoints.userById(userId));
      return UserSearchResult.fromJson(_data(res) as Map<String, dynamic>);
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<void> followUser(String userId) async {
    try {
      await _dio.post(ApiEndpoints.followUser(userId));
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<void> unfollowUser(String userId) async {
    try {
      await _dio.post(ApiEndpoints.unfollowUser(userId));
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<void> blockUser(String userId) async {
    try {
      await _dio.post(ApiEndpoints.blockUser(userId));
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<void> unblockUser(String userId) async {
    try {
      await _dio.post(ApiEndpoints.unblockUser(userId));
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<List<CommunityModel>> getMyOwnedCommunities() async {
    try {
      final res = await _dio.get(ApiEndpoints.myOwnedCommunities);
      final raw = _data(res);
      if (raw is List) {
        return raw
            .whereType<Map<String, dynamic>>()
            .map(CommunityModel.fromJson)
            .toList();
      }
      return [];
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<List<CommunityModel>> getJoinedCommunities() async {
    try {
      final res = await _dio.get(ApiEndpoints.myJoinedCommunities);
      final raw = _data(res);
      if (raw is List) {
        return raw
            .whereType<Map<String, dynamic>>()
            .map(CommunityModel.fromJson)
            .toList();
      }
      return [];
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<List<PostModel>> getUserPosts(String userId,
      {int page = 1, int limit = 10}) async {
    try {
      final res = await _dio.get(
        ApiEndpoints.getUserPosts,
        queryParameters: {'page': page, 'limit': limit},
      );
      final raw = _data(res);
      if (raw is List) {
        return raw
            .whereType<Map<String, dynamic>>()
            .map(PostModel.fromJson)
            .toList();
      }
      return [];
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<List<CommentModel>> getUserComments(String userId) async {
    try {
      final res = await _dio.get(ApiEndpoints.userComments(userId));
      final raw = _data(res);
      if (raw is List) {
        return raw
            .whereType<Map<String, dynamic>>()
            .map(CommentModel.fromJson)
            .toList();
      }
      return [];
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<UserModel> updateProfile({
    String? bio,
    File? profilePhoto,
    File? backgroundPhoto,
  }) async {
    try {
      final formData = FormData.fromMap({
        if (bio != null) 'bio': bio,
        if (profilePhoto != null)
          'profile_photo': await MultipartFile.fromFile(profilePhoto.path,
              filename: 'profile.jpg'),
        if (backgroundPhoto != null)
          'background_photo': await MultipartFile.fromFile(backgroundPhoto.path,
              filename: 'background.jpg'),
      });
      final res = await _dio.put(ApiEndpoints.me, data: formData);
      return UserModel.fromJson(_data(res) as Map<String, dynamic>);
    } catch (e) {
      throw parseError(e);
    }
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(dioClientProvider).dio);
});
