import 'dart:convert';

import 'package:http/http.dart' as http;

import '../error/exceptions.dart';

/// Client for the Marketo API worker.
///
/// The worker speaks plain JSON over REST and owns every Odoo call, so the
/// app never carries a backend key.
class ApiClient {
  ApiClient({required String baseUrl, http.Client? httpClient})
      : _baseUrl = baseUrl.endsWith('/')
            ? baseUrl.substring(0, baseUrl.length - 1)
            : baseUrl,
        _http = httpClient ?? http.Client();

  final String _baseUrl;
  final http.Client _http;

  Future<Object?> get(String path) async {
    final http.Response response = await _http.get(
      Uri.parse('$_baseUrl$path'),
      headers: const <String, String>{'Accept': 'application/json'},
    );
    return _decode(response);
  }

  Future<Object?> post(String path, Map<String, dynamic> body) async {
    final http.Response response = await _http.post(
      Uri.parse('$_baseUrl$path'),
      headers: const <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
        'Accept': 'application/json',
      },
      body: jsonEncode(body),
    );
    return _decode(response);
  }

  Object? _decode(http.Response response) {
    if (response.statusCode >= 400) {
      throw ServerException(
        _errorMessage(response),
        statusCode: response.statusCode,
      );
    }
    if (response.body.isEmpty) {
      return null;
    }
    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw const ParsingException('The API answered with a non JSON body');
    }
  }

  String _errorMessage(http.Response response) {
    try {
      final Object? decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final Object? error = decoded['error'];
        if (error is String && error.isNotEmpty) {
          return error;
        }
      }
    } on FormatException {
      // Fall through to the status based message.
    }
    return 'The API answered ${response.statusCode}';
  }
}
