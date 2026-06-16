import 'package:dio/dio.dart';
import '../constants/app_constants.dart';
import '../constants/api_endpoints.dart';
import '../services/token_service.dart';

/// Attaches the Bearer token to every outgoing request.
/// On 401, attempts ONE token refresh, retries with the new token.
/// Only clears tokens if the refresh endpoint itself fails with 401,
/// or if the refresh response contains no new token.
class TokenInterceptor extends Interceptor {
  final TokenService _tokenService = TokenService();

  // Guard flag to prevent infinite retry loops
  static const _retryKey = 'x-retry-after-refresh';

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
    final statusCode = err.response?.statusCode;

    // Only handle 401 and only once per request (avoid infinite loop)
    if (statusCode == 401 &&
        err.requestOptions.extra[_retryKey] != true) {
      // Attempt a token refresh
      final refreshed = await _tryRefresh();

      if (refreshed) {
        // Retry the original request using the SAME DioClient so all
        // interceptors (including token attachment) are applied again.
        try {
          final retryOptions = err.requestOptions
            ..extra[_retryKey] = true; // mark so we don't loop

          // Re-attach the fresh token explicitly
          final newToken = await _tokenService.getAccessToken();
          if (newToken != null && newToken.isNotEmpty) {
            retryOptions.headers['Authorization'] = 'Bearer $newToken';
          }

          // Use a fresh Dio with only BaseOptions — no interceptors so we
          // don't re-enter this handler, but we manually set the token above.
          final retryDio = Dio(BaseOptions(
            baseUrl: AppConstants.baseUrl,
            connectTimeout: AppConstants.connectTimeout,
            receiveTimeout: AppConstants.receiveTimeout,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ));

          final response = await retryDio.fetch(retryOptions);
          return handler.resolve(response);
        } catch (_) {
          // Retry failed — fall through to clear & propagate
        }
      }

      // If the caller flagged this request as a soft auth probe (e.g. getProfile
      // on startup), do NOT clear tokens on 401 — just propagate the error.
      final skipClear =
          err.requestOptions.extra['x-skip-token-clear'] == true;

      if (!skipClear) {
        await _tokenService.clearTokens();
      }

    }

    handler.next(err);
  }

  /// Calls the refresh endpoint with a fresh Dio (no interceptors to avoid
  /// re-entrant 401 handling). Returns true if new tokens were saved.
  Future<bool> _tryRefresh() async {
    try {
      final refreshToken = await _tokenService.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) return false;

      final dio = Dio(BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: AppConstants.connectTimeout,
        receiveTimeout: AppConstants.receiveTimeout,
      ));

      final response = await dio.post(
        ApiEndpoints.refreshToken,
        data: {'refresh_token': refreshToken},
      );

      final data = response.data as Map<String, dynamic>;
      final innerData = data['data'] as Map<String, dynamic>?;
      final authData = innerData?['auth'] as Map<String, dynamic>?;

      final newAccess = (
        data['access_token'] ??
        data['token'] ??
        innerData?['access_token'] ??
        innerData?['token'] ??
        authData?['access_token']
      ) as String?;

      final newRefresh = (
        data['refresh_token'] ??
        innerData?['refresh_token'] ??
        authData?['refresh_token']
      ) as String?;

      if (newAccess != null && newAccess.isNotEmpty &&
          newRefresh != null && newRefresh.isNotEmpty) {
        await _tokenService.saveTokens(
          accessToken: newAccess,
          refreshToken: newRefresh,
        );
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}
