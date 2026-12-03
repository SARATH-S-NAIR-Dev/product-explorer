import '../constants/app_strings.dart';

/// Base exception thrown by the data layer before being mapped to a [Failure].
abstract class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Thrown when the API returns an HTTP error (e.g., 404/500) or empty body.
class ServerException extends AppException {
  const ServerException(super.message, {this.statusCode});

  final int? statusCode;
}

/// Thrown when there is no internet connection or a request times out.
class NetworkException extends AppException {
  const NetworkException([
    super.message = AppStrings.networkConnectionError,
  ]);
}

/// Thrown when local cache has no saved entry or cannot be decoded.
class CacheException extends AppException {
  const CacheException([super.message = AppStrings.noSavedData]);
}
