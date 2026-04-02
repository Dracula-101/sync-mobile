import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sync/core/errors/error_parser.dart';
import 'package:sync/core/network/api_endpoints.dart';
import 'package:sync/core/network/dio_client.dart';
import 'package:sync/core/storage/storage_service.dart';
import 'package:sync/shared/models/user_model.dart';

class AuthRepository {
  final Dio _dio;
  final StorageService _storage;

  AuthRepository(this._dio, this._storage);

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(ApiEndpoints.login, data: {
        'email': email,
        'password': password,
      });
      final data = response.data['data'] as Map<String, dynamic>;
      final accessToken = data['access_token'] as String;
      final refreshToken = data['refresh_token'] as String;
      final expiresIn = data['expires_in'] as int? ?? 3600;
      await _storage.setAccessToken(accessToken);
      await _storage.setRefreshToken(refreshToken);
      await _storage.setTokenExpiry(
        DateTime.now().millisecondsSinceEpoch + expiresIn * 1000,
      );
      return UserModel.fromJson(data['user'] as Map<String, dynamic>);
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<UserModel> signup({
    required String email,
    required String password,
    required String username,
    File? profilePhoto,
    File? backgroundPhoto,
  }) async {
    try {
      final formData = FormData.fromMap({
        'email': email,
        'password': password,
        'username': username,
        if (profilePhoto != null)
          'profile_photo': await MultipartFile.fromFile(
            profilePhoto.path,
            filename: 'profile.jpg',
          ),
        if (backgroundPhoto != null)
          'background_photo': await MultipartFile.fromFile(
            backgroundPhoto.path,
            filename: 'background.jpg',
          ),
      });
      final response = await _dio.post(ApiEndpoints.signup, data: formData);
      final data = response.data['data'] as Map<String, dynamic>;
      final accessToken = data['access_token'] as String;
      final refreshToken = data['refresh_token'] as String;
      final expiresIn = data['expires_in'] as int? ?? 3600;
      await _storage.setAccessToken(accessToken);
      await _storage.setRefreshToken(refreshToken);
      await _storage.setTokenExpiry(
        DateTime.now().millisecondsSinceEpoch + expiresIn * 1000,
      );
      return UserModel.fromJson(data['user'] as Map<String, dynamic>);
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<void> forgotPassword(String email) async {
    try {
      await _dio.post(ApiEndpoints.forgotPassword, data: {'email': email});
    } catch (e) {
      throw parseError(e);
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post(ApiEndpoints.logout);
    } catch (_) {}
    await _storage.clearTokens();
  }

  Future<UserModel> getMe() async {
    try {
      final response = await _dio.get(ApiEndpoints.me);
      final data = response.data['data'] as Map<String, dynamic>;
      return UserModel.fromJson(data);
    } catch (e) {
      throw parseError(e);
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  final storage = ref.watch(storageServiceProvider);
  return AuthRepository(dioClient.dio, storage);
});
