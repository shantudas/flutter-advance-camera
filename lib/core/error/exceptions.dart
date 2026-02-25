/// Base exception class
class AppException implements Exception {
  final String message;

  AppException(this.message);

  @override
  String toString() => message;
}

/// Camera-related exceptions
class AppCameraException extends AppException {
  AppCameraException(super.message);
}

/// Permission-related exceptions
class PermissionException extends AppException {
  PermissionException(super.message);
}

/// Storage-related exceptions
class StorageException extends AppException {
  StorageException(super.message);
}

/// Sync-related exceptions
class SyncException extends AppException {
  SyncException(super.message);
}

/// Network-related exceptions
class NetworkException extends AppException {
  NetworkException(super.message);
}

/// Server-related exceptions
class ServerException extends AppException {
  ServerException(super.message);
}

/// Cache-related exceptions
class CacheException extends AppException {
  CacheException(super.message);
}
