import 'package:equatable/equatable.dart';

/// Base class for all failures in the app
abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

/// Camera-related failures
class CameraFailure extends Failure {
  const CameraFailure(super.message);
}

/// Permission-related failures
class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}

/// Storage-related failures
class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

/// Sync and network-related failures
class SyncFailure extends Failure {
  const SyncFailure(super.message);
}

/// Network connectivity failures
class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// Generic server failures
class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

/// Cache failures
class CacheFailure extends Failure {
  const CacheFailure(super.message);
}
