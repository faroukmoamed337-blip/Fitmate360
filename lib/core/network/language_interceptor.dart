import 'package:dio/dio.dart';

/// Injects the `Accept-Language` header into every outgoing request.
///
/// The locale string is supplied via a callback so this interceptor stays
/// decoupled from any specific state-management layer (Provider, Riverpod …).
///
/// Usage – register in [DioClient.init]:
/// ```dart
/// LanguageInterceptor(localeGetter: () => localeProvider.acceptLanguage)
/// ```
class LanguageInterceptor extends Interceptor {
  final String Function() localeGetter;

  const LanguageInterceptor({required this.localeGetter});

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['Accept-Language'] = localeGetter();
    handler.next(options);
  }
}
