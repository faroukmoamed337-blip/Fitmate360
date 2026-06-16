import 'package:dio/dio.dart';
import '../constants/app_constants.dart';
import 'language_interceptor.dart';
import 'token_interceptor.dart';
import 'logging_interceptor.dart';
import 'error_interceptor.dart';

/// Singleton Dio client factory with all interceptors pre-configured.
///
/// MUST call [init] once at app startup (before any network request).
/// Pass [localeGetter] so the [LanguageInterceptor] can read the live locale.
class DioClient {
  DioClient._();
  static DioClient? _instance;
  static DioClient get instance => _instance ??= DioClient._();

  late final Dio _dio;

  /// Call once during DI setup — typically in `main()` after providers are ready.
  ///
  /// [localeGetter] returns the current `Accept-Language` string, e.g. `"ar-KW"`.
  void init({
    String? baseUrl,
    required String Function() localeGetter,
  }) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl ?? AppConstants.baseUrl,
        connectTimeout: AppConstants.connectTimeout,
        receiveTimeout: AppConstants.receiveTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.addAll([
      LanguageInterceptor(localeGetter: localeGetter),
      TokenInterceptor(),
      LoggingInterceptor(),
      ErrorInterceptor(),
    ]);
  }

  Dio get dio => _dio;
}
