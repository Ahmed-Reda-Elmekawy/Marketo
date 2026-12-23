/// Domain-level failure returned by repositories.
class Failure {
  const Failure(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => 'Failure(code: $code, message: $message)';
}

/// The data source could not be reached or answered with an error.
class NetworkFailure extends Failure {
  const NetworkFailure(super.message, {super.code});
}

/// The local data source could not provide the requested data.
class CacheFailure extends Failure {
  const CacheFailure(super.message, {super.code});
}
