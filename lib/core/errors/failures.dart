/// Base class representing domain and data layer failures in the application.
abstract class Failure {
  final String message;
  final String? code;

  const Failure(this.message, {this.code});

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Failure && other.message == message && other.code == code;
  }

  @override
  int get hashCode => Object.hash(message, code);

  @override
  String toString() => '$runtimeType(message: $message, code: $code)';
}

/// Represents authentication-specific failures (e.g., invalid credentials, disabled account).
class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.code});
}

/// Represents remote server or network operational failures.
class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.code});
}
