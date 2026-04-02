import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:sync/core/network/api_endpoints.dart';
import 'package:sync/core/storage/storage_service.dart';

class AuthInterceptor extends Interceptor {
  final StorageService _storage;
  final Dio _dio;
  final GlobalKey<NavigatorState> navigatorKey;

  AuthInterceptor(this._storage, this._dio, this.navigatorKey);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _storage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
      DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      final refreshed = await _tryRefresh();
      if (refreshed) {
        // Retry original request with new token
        final opts = err.requestOptions;
        opts.headers['Authorization'] = 'Bearer ${_storage.getAccessToken()}';
        try {
          final response = await _dio.fetch(opts);
          handler.resolve(response);
          return;
        } catch (_) {}
      }
      // Refresh failed — clear and navigate to login
      await _storage.clearTokens();
      navigatorKey.currentState
          ?.pushNamedAndRemoveUntil('/login', (_) => false);
    }
    handler.next(err);
  }

  Future<bool> _tryRefresh() async {
    final accessToken = _storage.getAccessToken();
    final refreshToken = _storage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return false;

    try {
      final response = await _dio.post(
        ApiEndpoints.refreshToken,
        data: {
          'access_token': accessToken ?? '',
          'refresh_token': refreshToken,
        },
        options: Options(headers: {'Authorization': null}),
      );
      final data = response.data['data'] as Map<String, dynamic>?;
      if (data != null) {
        final newAccess = data['access_token'] as String?;
        final newRefresh = data['refresh_token'] as String?;
        if (newAccess != null) {
          await _storage.setAccessToken(newAccess);
          if (newRefresh != null) await _storage.setRefreshToken(newRefresh);
          return true;
        }
      }
    } catch (_) {}
    return false;
  }
}
