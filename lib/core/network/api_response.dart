class ApiMeta {
  final bool success;
  final int statusCode;
  final String timestamp;

  ApiMeta({
    required this.success,
    required this.statusCode,
    required this.timestamp,
  });

  factory ApiMeta.fromJson(Map<String, dynamic> json) => ApiMeta(
        success: json['success'] as bool? ?? false,
        statusCode: json['status_code'] as int? ?? 0,
        timestamp: json['timestamp'] as String? ?? '',
      );
}

class ApiError {
  final String code;
  final String message;
  final String? detail;

  ApiError({required this.code, required this.message, this.detail});

  factory ApiError.fromJson(Map<String, dynamic> json) => ApiError(
        code: json['code'] as String? ?? '',
        message: json['message'] as String? ?? 'An error occurred',
        detail: json['detail'] as String?,
      );
}

class ApiResponse<T> {
  final ApiMeta meta;
  final String message;
  final T? data;
  final List<ApiError> errors;

  ApiResponse({
    required this.meta,
    required this.message,
    this.data,
    this.errors = const [],
  });

  bool get isSuccess => meta.success;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromData,
  ) {
    final errorsRaw = json['errors'];
    final List<ApiError> errors = errorsRaw is List
        ? errorsRaw
            .whereType<Map<String, dynamic>>()
            .map(ApiError.fromJson)
            .toList()
        : [];

    return ApiResponse<T>(
      meta: ApiMeta.fromJson(json['meta'] as Map<String, dynamic>? ?? {}),
      message: json['message'] as String? ?? '',
      data: json['data'] != null && fromData != null
          ? fromData(json['data'])
          : null,
      errors: errors,
    );
  }
}
