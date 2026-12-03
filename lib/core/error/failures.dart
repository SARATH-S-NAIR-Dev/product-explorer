import 'package:equatable/equatable.dart';

import '../constants/app_strings.dart';

/// Domain-level failure representation returned by repositories and use cases.
abstract class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = AppStrings.networkFailureMessage,
  ]);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = AppStrings.unableToLoadSavedData]);
}
