/// Represents the outcome of any async operation in the domain layer.
///
/// Pattern:
/// ```dart
/// final result = await authRepository.login(email, password);
/// if (result is Success) { ... }
/// if (result is Failure) { showError(result.exception.message); }
/// ```
sealed class Result<T> {
  const Result();
}

/// Operation succeeded. [data] holds the returned value.
final class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

/// Operation failed. [exception] is a typed [AppException].
final class Failure<T> extends Result<T> {
  final Exception exception;
  const Failure(this.exception);
}

/// Extension helpers for ergonomic handling.
extension ResultX<T> on Result<T> {
  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;

  T? get dataOrNull => switch (this) {
        Success<T> s => s.data,
        _ => null,
      };

  Exception? get exceptionOrNull => switch (this) {
        Failure<T> f => f.exception,
        _ => null,
      };

  R when<R>({
    required R Function(T data) success,
    required R Function(Exception exception) failure,
  }) =>
      switch (this) {
        Success<T> s => success(s.data),
        Failure<T> f => failure(f.exception),
        _ => throw StateError('Unhandled Result subtype'),
      };
}
