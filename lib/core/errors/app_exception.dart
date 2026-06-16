/// Typed exception hierarchy for FitMate360.
///
/// Use [AppException] as the error type throughout the domain layer
/// so the UI layer never has to deal with raw Dio or platform exceptions.
class AppException implements Exception {
  final String message;
  final int? statusCode;

  /// Backend-specific error code, e.g. PROGRAM_PAUSED, WORKOUT_EXERCISES_STILL_OPEN.
  final String? errorCode;

  const AppException({
    required this.message,
    this.statusCode,
    this.errorCode,
  });

  // ── Named constructors (factory patterns) ──────────────────────────────────
  const AppException.network()
      : message = 'No internet connection. Check your network.',
        statusCode = null,
        errorCode = null;

  const AppException.timeout()
      : message = 'The request timed out. Please try again.',
        statusCode = null,
        errorCode = null;

  const AppException.unauthorized()
      : message = 'Session expired. Please log in again.',
        statusCode = 401,
        errorCode = null;

  const AppException.forbidden()
      : message = 'You do not have permission to perform this action.',
        statusCode = 403,
        errorCode = null;

  const AppException.notFound()
      : message = 'The requested resource was not found.',
        statusCode = 404,
        errorCode = null;

  const AppException.server({String? message, int? statusCode, this.errorCode})
      : message = message ?? 'An unexpected server error occurred.',
        statusCode = statusCode;

  const AppException.unknown()
      : message = 'An unexpected error occurred. Please try again.',
        statusCode = null,
        errorCode = null;

  // ── Sprint-1 specific error codes ─────────────────────────────────────────
  bool get isProgramPaused => errorCode == 'PROGRAM_PAUSED';
  bool get isExercisesStillOpen => errorCode == 'WORKOUT_EXERCISES_STILL_OPEN';
  bool get isUnenrollBlockedByActiveWorkout =>
      errorCode == 'PROGRAM_UNENROLL_IN_PROGRESS_WORKOUT_EXISTS';

  @override
  String toString() =>
      'AppException(statusCode: $statusCode, errorCode: $errorCode, message: $message)';
}
