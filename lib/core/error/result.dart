import 'failures.dart';

/// Sealed Dart 3 return type forcing callers to handle both success and failure.
sealed class Result<T> {
  const Result();
}

/// Wraps a successful return value of type [T].
final class Success<T> extends Result<T> {
  const Success(this.data);

  final T data;
}

/// Wraps a domain [Failure] instead of throwing an uncaught exception.
final class FailureResult<T> extends Result<T> {
  const FailureResult(this.failure);

  final Failure failure;
}
