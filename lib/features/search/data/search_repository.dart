import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sync/core/errors/error_parser.dart';
import 'package:sync/core/network/api_endpoints.dart';
import 'package:sync/core/network/dio_client.dart';
import 'package:sync/shared/models/community_model.dart';
import 'package:sync/shared/models/user_search_result.dart';

class SearchRepository {
  SearchRepository(this._dio);
  final Dio _dio;

  dynamic _data(Response res) => res.data['data'] ?? res.data;

  Future<List<UserSearchResult>> searchUsers(String query) async {
    try {
      final res = await _dio.get(
        ApiEndpoints.userSearch,
        queryParameters: {'query': query},
      );
      final raw = _data(res);
      if (raw is List) {
        return raw
            .whereType<Map<String, dynamic>>()
            .map(UserSearchResult.fromJson)
            .toList();
      }
      return [];
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<List<CommunityModel>> searchCommunities(String query) async {
    try {
      final res = await _dio.get(
        ApiEndpoints.searchCommunities,
        queryParameters: {'query': query},
      );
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

  Future<List<CommunityModel>> trendingCommunities() async {
    try {
      final res = await _dio.get(ApiEndpoints.trendingCommunities);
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
}

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  return SearchRepository(ref.watch(dioClientProvider).dio);
});
