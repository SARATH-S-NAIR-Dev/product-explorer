import 'package:equatable/equatable.dart';

import '../constants/app_strings.dart';

/// Domain-level error object returned inside [FailureResult] to BLoCs and UI.
abstract class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Represents a server-side failure (e.g., 404 or 5xx response).
class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

/// Represents a connectivity or timeout failure with no cached fallback.
class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = AppStrings.networkFailureMessage,
  ]);
}

/// Represents a local storage read/decode failure.
class CacheFailure extends Failure {
  const CacheFailure([super.message = AppStrings.unableToLoadSavedData]);
}
