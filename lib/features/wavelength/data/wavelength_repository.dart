import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sync/core/errors/error_parser.dart';
import 'package:sync/core/network/api_endpoints.dart';
import 'package:sync/core/network/dio_client.dart';
import 'package:sync/shared/models/community_model.dart';
import 'package:sync/shared/models/post_model.dart';

class WavelengthRepository {
  WavelengthRepository(this._dio);
  final Dio _dio;

  dynamic _data(Response res) => res.data['data'] ?? res.data;

  Future<CommunityModel> getCommunity(String communityId) async {
    try {
      final res = await _dio.get(ApiEndpoints.getCommunity(communityId));
      return CommunityModel.fromJson(_data(res) as Map<String, dynamic>);
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<CommunityModel> createCommunity({
    required String name,
    required String description,
    List<String> tagIds = const [],
  }) async {
    try {
      final formData = FormData.fromMap({
        'name': name,
        'description': description,
        if (tagIds.isNotEmpty) 'tag_ids': tagIds,
      });
      final res = await _dio.post(ApiEndpoints.createCommunity, data: formData);
      return CommunityModel.fromJson(_data(res) as Map<String, dynamic>);
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<void> joinWavelength(String communityId) async {
    try {
      await _dio.post(ApiEndpoints.joinCommunity(communityId));
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<void> leaveWavelength(String communityId) async {
    try {
      await _dio.post(ApiEndpoints.leaveCommunity(communityId));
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
}

final wavelengthRepositoryProvider = Provider<WavelengthRepository>((ref) {
  return WavelengthRepository(ref.watch(dioClientProvider).dio);
});
