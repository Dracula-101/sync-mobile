class AppException implements Exception {
  final String code;
  final String message;
  final String? detail;

  const AppException({
    required this.code,
    required this.message,
    this.detail,
  });

  @override
  String toString() => 'AppException($code): $message';
}
