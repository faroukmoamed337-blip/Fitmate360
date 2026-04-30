import 'package:dio/dio.dart';
import '../errors/app_exception.dart';

/// Converts [DioException] into typed [AppException]s for clean error handling.
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return handler.reject(
          DioException(
            requestOptions: err.requestOptions,
            error: const AppException.timeout(),
            type: err.type,
          ),
        );

      case DioExceptionType.badResponse:
        final statusCode = err.response?.statusCode;
        final message = _parseErrorMessage(err.response);
        return handler.reject(
          DioException(
            requestOptions: err.requestOptions,
            response: err.response,
            error: AppException.server(message: message, statusCode: statusCode),
            type: err.type,
          ),
        );

      case DioExceptionType.connectionError:
        return handler.reject(
          DioException(
            requestOptions: err.requestOptions,
            error: const AppException.network(),
            type: err.type,
          ),
        );

      default:
        return handler.next(err);
    }
  }

  String _parseErrorMessage(Response? response) {
    try {
      final data = response?.data;
      if (data is Map) {
        return data['message'] as String? ??
            data['error'] as String? ??
            'Unknown server error';
      }
    } catch (_) {}
    return 'Unknown server error';
  }
}
