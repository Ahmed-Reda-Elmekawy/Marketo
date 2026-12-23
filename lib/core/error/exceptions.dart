/// Thrown by data sources; repositories convert these into failures.
class ServerException implements Exception {
  const ServerException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;
}

/// Thrown when a data source cannot parse the payload it received.
class ParsingException implements Exception {
  const ParsingException(this.message);

  final String message;
}
