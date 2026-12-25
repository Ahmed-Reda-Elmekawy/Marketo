import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:marketo/core/error/exceptions.dart';
import 'package:marketo/core/network/api_client.dart';
import 'package:marketo/features/catalog/data/datasources/api_catalog_data_source.dart';

void main() {
  group('ApiCatalogDataSource', () {
    test('maps the products payload', () async {
      final MockClient httpClient = MockClient((http.Request request) async {
        expect(request.url.path, '/products');
        return http.Response(
          jsonEncode(<Map<String, dynamic>>[
            <String, dynamic>{
              'id': 12,
              'name': 'Wireless Earbuds Pro',
              'price': 1299,
              'image_url': 'https://odoo.test/web/image/product.template/12/image_512',
              'category': 3,
              'sku': 'SKU-1',
            },
          ]),
          200,
          headers: <String, String>{'content-type': 'application/json'},
        );
      });

      final ApiCatalogDataSource source = ApiCatalogDataSource(
        client: ApiClient(baseUrl: 'https://api.test', httpClient: httpClient),
      );

      final products = await source.fetchProducts();

      expect(products.length, 1);
      expect(products.first.id, '12');
      expect(products.first.price, 1299);
      expect(products.first.oldPrice, isNull);
      expect(products.first.categoryId, '3');
      expect(products.first.imageUrl, contains('/web/image/product.template/12/'));
    });

    test('maps the categories payload', () async {
      final MockClient httpClient = MockClient((http.Request request) async {
        expect(request.url.path, '/categories');
        return http.Response(
          jsonEncode(<Map<String, dynamic>>[
            <String, dynamic>{'id': 3, 'name': 'Electronics'},
          ]),
          200,
        );
      });

      final ApiCatalogDataSource source = ApiCatalogDataSource(
        client: ApiClient(baseUrl: 'https://api.test', httpClient: httpClient),
      );

      final categories = await source.fetchCategories();

      expect(categories.single.id, '3');
      expect(categories.single.nameEn, 'Electronics');
    });

    test('raises a server exception when the API fails', () async {
      final MockClient httpClient = MockClient(
        (http.Request request) async =>
            http.Response(jsonEncode(<String, String>{'error': 'boom'}), 502),
      );

      final ApiCatalogDataSource source = ApiCatalogDataSource(
        client: ApiClient(baseUrl: 'https://api.test', httpClient: httpClient),
      );

      expect(source.fetchProducts(), throwsA(isA<ServerException>()));
    });
  });
}
