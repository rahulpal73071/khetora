import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logger/logger.dart';

import '../constants/app_constants.dart';
import 'api_exception.dart';

/// Central Dio instance used by every repository in the app.
///
/// Responsibilities:
///  - attaches the JWT access token to every request
///  - transparently refreshes an expired access token on a single 401 and
///    retries the original request exactly once (never loops)
///  - retries idempotent GET requests up to 2 times on network/timeout errors
///  - normalizes every failure into an [ApiException]
class DioClient {
  DioClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.apiBaseUrl,
        connectTimeout: AppConstants.connectTimeout,
        receiveTimeout: AppConstants.receiveTimeout,
        headers: {'Accept': 'application/json'},
      ),
    );
    _dio.interceptors.addAll([_authInterceptor(), _retryInterceptor(), _logInterceptor()]);
  }

  static final DioClient _instance = DioClient._internal();
  factory DioClient() => _instance;

  late final Dio _dio;
  final _secureStorage = const FlutterSecureStorage();
  final _logger = Logger();

  Dio get dio => _dio;

  bool _isRefreshing = false;

  Interceptor _authInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _secureStorage.read(key: AppConstants.keyAccessToken);
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final isUnauthorized = error.response?.statusCode == 401;
        final isRetry = error.requestOptions.extra['retried'] == true;

        if (isUnauthorized && !isRetry && !_isRefreshing) {
          _isRefreshing = true;
          try {
            final refreshed = await _refreshAccessToken();
            _isRefreshing = false;

            if (refreshed) {
              final retryOptions = error.requestOptions;
              retryOptions.extra['retried'] = true;
              final newToken = await _secureStorage.read(key: AppConstants.keyAccessToken);
              retryOptions.headers['Authorization'] = 'Bearer $newToken';
              final response = await _dio.fetch(retryOptions);
              return handler.resolve(response);
            }
          } catch (_) {
            _isRefreshing = false;
          }
          await _clearSession();
        }
        handler.next(error);
      },
    );
  }

  Interceptor _retryInterceptor() {
    return InterceptorsWrapper(
      onError: (error, handler) async {
        final isRetryable = error.type == DioExceptionType.connectionTimeout ||
            error.type == DioExceptionType.receiveTimeout ||
            error.type == DioExceptionType.connectionError;
        final isGet = error.requestOptions.method == 'GET';
        final attempts = (error.requestOptions.extra['attempts'] ?? 0) as int;

        if (isRetryable && isGet && attempts < 2) {
          error.requestOptions.extra['attempts'] = attempts + 1;
          await Future.delayed(Duration(milliseconds: 500 * (attempts + 1)));
          try {
            final response = await _dio.fetch(error.requestOptions);
            return handler.resolve(response);
          } catch (_) {
            // fall through to propagate the original error
          }
        }
        handler.next(error);
      },
    );
  }

  Interceptor _logInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) {
        _logger.d('--> ${options.method} ${options.uri}');
        handler.next(options);
      },
      onResponse: (response, handler) {
        _logger.d('<-- ${response.statusCode} ${response.requestOptions.uri}');
        handler.next(response);
      },
      onError: (error, handler) {
        _logger.w('x-- ${error.requestOptions.uri}: ${error.message}');
        handler.next(error);
      },
    );
  }

  Future<bool> _refreshAccessToken() async {
    final refreshToken = await _secureStorage.read(key: AppConstants.keyRefreshToken);
    if (refreshToken == null) return false;

    try {
      final response = await Dio(BaseOptions(baseUrl: AppConstants.apiBaseUrl)).post(
        '/auth/token/refresh/',
        data: {'refresh': refreshToken},
      );
      final newAccess = response.data['access'] as String?;
      if (newAccess == null) return false;
      await _secureStorage.write(key: AppConstants.keyAccessToken, value: newAccess);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _clearSession() async {
    await _secureStorage.delete(key: AppConstants.keyAccessToken);
    await _secureStorage.delete(key: AppConstants.keyRefreshToken);
  }

  /// Converts any thrown error from a Dio call into a clean [ApiException]
  /// for repositories/providers to catch and surface via a snackbar.
  static ApiException toApiException(Object error) {
    if (error is ApiException) return error;
    if (error is! DioException) {
      return ApiException(message: 'An unexpected error occurred.');
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException.timeout();
      case DioExceptionType.connectionError:
        return ApiException.network();
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;
        String message = 'Something went wrong. Please try again.';
        if (data is Map && data['errors'] != null) {
          message = _flattenErrors(data['errors']);
        }
        if (statusCode == 401) return ApiException.unauthorized();
        if (statusCode != null && statusCode >= 500) return ApiException.server();
        return ApiException(message: message, statusCode: statusCode, errors: data);
      default:
        return ApiException(message: error.message ?? 'An unexpected error occurred.');
    }
  }

  static String _flattenErrors(dynamic errors) {
    if (errors is String) return errors;
    if (errors is List) return errors.map((e) => e.toString()).join('\n');
    if (errors is Map) {
      return errors.entries.map((e) => '${e.value is List ? (e.value as List).join(", ") : e.value}').join('\n');
    }
    return 'Something went wrong. Please try again.';
  }
}
