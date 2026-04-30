/// Typed exception hierarchy for FitMate360.
///
/// Use [AppException] as the error type throughout the domain layer
/// so the UI layer never has to deal with raw Dio or platform exceptions.
class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException({
    required this.message,
    this.statusCode,
  });

  // ── Named constructors (factory patterns) ──────────────────────────────────
  const AppException.network()
      : message = 'No internet connection. Check your network.',
        statusCode = null;

  const AppException.timeout()
      : message = 'The request timed out. Please try again.',
        statusCode = null;

  const AppException.unauthorized()
      : message = 'Session expired. Please log in again.',
        statusCode = 401;

  const AppException.forbidden()
      : message = 'You do not have permission to perform this action.',
        statusCode = 403;

  const AppException.notFound()
      : message = 'The requested resource was not found.',
        statusCode = 404;

  const AppException.server({String? message, int? statusCode})
      : message = message ?? 'An unexpected server error occurred.',
        statusCode = statusCode;

  const AppException.unknown()
      : message = 'An unexpected error occurred. Please try again.',
        statusCode = null;

  @override
  String toString() =>
      'AppException(statusCode: $statusCode, message: $message)';
}
