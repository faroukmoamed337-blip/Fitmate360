import 'package:dio/dio.dart';
import '../services/token_service.dart';
import '../constants/app_constants.dart';

/// Attaches the Bearer token to every outgoing request.
/// On 401, attempts a token refresh and retries the request once.
class TokenInterceptor extends Interceptor {
  final TokenService _tokenService = TokenService();

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokenService.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      // Attempt token refresh
      final refreshed = await _tokenService.refreshToken();
      if (refreshed) {
        // Retry original request with new token
        final token = await _tokenService.getAccessToken();
        err.requestOptions.headers['Authorization'] = 'Bearer $token';
        try {
          final dio = Dio();
          final response = await dio.fetch(err.requestOptions);
          return handler.resolve(response);
        } catch (_) {}
      }
      // Could not refresh — force logout
      await _tokenService.clearTokens();
    }
    handler.next(err);
  }
}
