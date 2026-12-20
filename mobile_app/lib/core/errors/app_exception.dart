sealed class AppException implements Exception {
  const AppException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

class ApiException extends AppException {
  const ApiException(super.message, {super.cause, this.statusCode});

  final int? statusCode;
}

class AuthException extends AppException {
  const AuthException(super.message, {super.cause});
}

class StorageException extends AppException {
  const StorageException(super.message, {super.cause});
}

class RequestCancelledException extends AppException {
  const RequestCancelledException() : super('Request cancelled.');
}
