import 'package:dio/dio.dart';
import 'package:sync/core/errors/app_exception.dart';
import 'package:sync/core/network/api_response.dart';

AppException parseError(Object error) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      final errorsRaw = data['errors'];
      if (errorsRaw is List && errorsRaw.isNotEmpty) {
        final firstError =
            ApiError.fromJson(errorsRaw.first as Map<String, dynamic>);
        return AppException(
          code: firstError.code,
          message: firstError.message,
          detail: firstError.detail,
        );
      }
      final msg = data['message'] as String?;
      if (msg != null) {
        return AppException(code: 'api_error', message: msg);
      }
    }
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return const AppException(
            code: 'timeout', message: 'Connection timed out. Try again.');
      case DioExceptionType.connectionError:
        return const AppException(
            code: 'no_internet', message: 'No internet connection.');
      default:
        return AppException(
          code: 'network_error',
          message: error.message ?? 'Network error occurred.',
        );
    }
  }
  if (error is AppException) return error;
  return AppException(code: 'unknown', message: error.toString());
}
