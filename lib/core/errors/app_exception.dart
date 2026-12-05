enum AppErrorType {
  missingApiKey,
  network,
  timeout,
  unauthorized,
  server,
  invalidResponse,
  emptyResponse,
}

class AppException implements Exception {
  final AppErrorType type;
  final String message;

  const AppException(this.type, this.message);

  @override
  String toString() => message;
}
