import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sync/core/network/auth_interceptor.dart';
import 'package:sync/core/storage/storage_service.dart';

const String _baseUrl = 'https://sync-backend-170167977947.asia-south1.run.app/api/v1';

class DioClient {
  late final Dio dio;

  DioClient._({
    required StorageService storage,
    required GlobalKey<NavigatorState> navigatorKey,
  }) {
    dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.add(AuthInterceptor(storage, dio, navigatorKey));
    dio.interceptors.add(LogInterceptor(
      request: false,
      responseBody: true,
      requestBody: true,
      error: true,
    ));
  }

  static DioClient? _instance;

  static DioClient getInstance({
    required StorageService storage,
    required GlobalKey<NavigatorState> navigatorKey,
  }) {
    _instance ??= DioClient._(storage: storage, navigatorKey: navigatorKey);
    return _instance!;
  }
}

// Providers
final storageServiceProvider = Provider<StorageService>((ref) {
  throw UnimplementedError('storageServiceProvider must be overridden');
});

final navigatorKeyProvider = Provider<GlobalKey<NavigatorState>>((ref) {
  return GlobalKey<NavigatorState>();
});

final dioClientProvider = Provider<DioClient>((ref) {
  final storage = ref.watch(storageServiceProvider);
  final navigatorKey = ref.watch(navigatorKeyProvider);
  return DioClient.getInstance(storage: storage, navigatorKey: navigatorKey);
});
