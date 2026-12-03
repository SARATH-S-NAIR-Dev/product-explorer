import '../constants/app_strings.dart';

/// Base exception for data-layer errors before mapping to domain failures.
abstract class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Thrown when the remote server returns a non-2xx response or invalid payload.
class ServerException extends AppException {
  const ServerException(super.message, {this.statusCode});

  final int? statusCode;
}

/// Thrown when the device has no network connectivity or the request times out.
class NetworkException extends AppException {
  const NetworkException([
    super.message = AppStrings.networkConnectionError,
  ]);
}

/// Thrown when reading from or writing to local cache fails or cache is empty.
class CacheException extends AppException {
  const CacheException([super.message = AppStrings.noSavedData]);
}
