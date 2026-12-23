import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import 'catalog_remote_data_source.dart';

/// Reads products and categories from the Marketo Odoo database over Odoo's
/// JSON-RPC endpoints.
///
/// Credentials arrive through `AppConfig` (build-time defines), never from the
/// repository. Any transport or payload problem is raised as a
/// [ServerException] so the repository can fall back to the demo catalog.
class OdooCatalogDataSource implements CatalogRemoteDataSource {
  OdooCatalogDataSource({
    required this.baseUrl,
    required this.database,
    required this.login,
    required this.password,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final String database;
  final String login;
  final String password;
  final http.Client _client;

  String? _sessionId;

  static const List<String> _productFields = <String>[
    'id',
    'name',
    'list_price',
    'categ_id',
    'description_sale',
  ];

  Future<void> _ensureSession() async {
    if (_sessionId != null) {
      return;
    }
    final http.Response response = await _post('/web/session/authenticate', <
        String, dynamic>{
      'db': database,
      'login': login,
      'password': password,
    });
    final Map<String, dynamic> body = _decode(response);
    final Map<String, dynamic>? result = body['result'] as Map<String, dynamic>?;
    if (result == null) {
      throw const ServerException('Odoo authentication failed');
    }
    final String? cookie = response.headers['set-cookie'];
    if (cookie != null && cookie.isNotEmpty) {
      _sessionId = cookie.split(';').first;
    }
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> params,
  ) async {
    final Map<String, dynamic> payload = <String, dynamic>{
      'jsonrpc': '2.0',
      'method': 'call',
      'params': params,
    };
    final http.Response response = await _client.post(
      Uri.parse('$baseUrl$path'),
      headers: <String, String>{
        'Content-Type': 'application/json',
        if (_sessionId != null) 'Cookie': _sessionId!,
      },
      body: jsonEncode(payload),
    );
    if (response.statusCode >= 400) {
      throw ServerException(
        'Odoo answered ${response.statusCode}',
        statusCode: response.statusCode,
      );
    }
    return _decode(response);
  }

  Map<String, dynamic> _decode(http.Response response) {
    try {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on FormatException {
      throw const ParsingException('Odoo answered with a non JSON body');
    }
  }

  Future<List<Map<String, dynamic>>> _callKw(
    String model,
    String method,
    List<dynamic> args, {
    Map<String, dynamic> kwargs = const <String, dynamic>{},
  }) async {
    await _ensureSession();
    final Map<String, dynamic> body =
        await _post('/web/dataset/call_kw', <String, dynamic>{
      'model': model,
      'method': method,
      'args': args,
      'kwargs': kwargs,
    });
    final Object? result = body['result'];
    if (result is! List) {
      throw const ParsingException('Unexpected Odoo payload');
    }
    return result
        .whereType<Map<String, dynamic>>()
        .toList(growable: false);
  }

  @override
  Future<List<Category>> fetchCategories() async {
    final List<Map<String, dynamic>> rows = await _callKw(
      'product.category',
      'search_read',
      <dynamic>[
        <dynamic>[],
      ],
      kwargs: <String, dynamic>{
        'fields': <String>['id', 'name'],
      },
    );
    return rows
        .map(
          (Map<String, dynamic> row) => Category(
            id: '${row['id']}',
            nameEn: '${row['name'] ?? ''}',
            nameAr: '${row['name'] ?? ''}',
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<List<Product>> fetchProducts() async {
    final List<Map<String, dynamic>> rows = await _callKw(
      'product.template',
      'search_read',
      <dynamic>[
        <dynamic>[
          <dynamic>['sale_ok', '=', true],
        ],
      ],
      kwargs: <String, dynamic>{
        'fields': _productFields,
        'limit': 200,
      },
    );
    return rows.map(_toProduct).toList(growable: false);
  }

  Product _toProduct(Map<String, dynamic> row) {
    final Object? category = row['categ_id'];
    final String categoryId = category is List && category.isNotEmpty
        ? '${category.first}'
        : '';
    final String name = '${row['name'] ?? ''}'.trim();
    final Object? price = row['list_price'];

    return Product(
      id: '${row['id']}',
      categoryId: categoryId,
      nameEn: name,
      nameAr: name,
      descriptionEn: '${row['description_sale'] ?? ''}'.trim(),
      descriptionAr: '${row['description_sale'] ?? ''}'.trim(),
      price: price is num ? price.toDouble() : 0,
      emoji: '🛍️',
    );
  }
}
