/// Uniform exception type surfaced to the UI layer, translated from Dio
/// errors and the backend's `{"success": false, "errors": ...}` envelope
/// (see apps.core.exceptions.custom_exception_handler on the backend).
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic errors;

  ApiException({required this.message, this.statusCode, this.errors});

  factory ApiException.network() => ApiException(
        message: 'No internet connection. Please check your network and try again.',
      );

  factory ApiException.timeout() => ApiException(
        message: 'The request timed out. Please try again.',
      );

  factory ApiException.unauthorized() => ApiException(
        message: 'Your session has expired. Please log in again.',
        statusCode: 401,
      );

  factory ApiException.server() => ApiException(
        message: 'Something went wrong on our end. Please try again shortly.',
        statusCode: 500,
      );

  @override
  String toString() => message;
}
