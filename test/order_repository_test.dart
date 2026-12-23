import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:marketo/core/error/failures.dart';
import 'package:marketo/core/network/api_client.dart';
import 'package:marketo/features/cart/domain/entities/cart_item.dart';
import 'package:marketo/features/catalog/domain/entities/product.dart';
import 'package:marketo/features/checkout/data/api_order_data_source.dart';
import 'package:marketo/features/checkout/data/order_repository_impl.dart';

const Product _product = Product(
  id: '12',
  categoryId: '3',
  nameEn: 'Earbuds',
  nameAr: 'سماعات',
  descriptionEn: 'Demo',
  descriptionAr: 'تجريبي',
  price: 100,
);

List<CartItem> _items() => <CartItem>[
      const CartItem(product: _product, quantity: 2),
    ];

void main() {
  group('OrderRepositoryImpl', () {
    test('demo mode issues a local reference', () async {
      const OrderRepositoryImpl repository = OrderRepositoryImpl();

      final String orderName = await repository.submitOrder(
        customerName: 'Ahmed',
        phone: '01000000000',
        address: 'Street',
        city: 'Mansoura',
        items: _items(),
      );

      expect(orderName.startsWith('MK-'), isTrue);
    });

    test('posts the order and returns the Odoo reference', () async {
      final MockClient httpClient = MockClient((http.Request request) async {
        expect(request.url.path, '/orders');
        final Map<String, dynamic> body =
            jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['items'], isA<List<dynamic>>());
        expect((body['customer'] as Map<String, dynamic>)['phone'],
            '01000000000');
        return http.Response(
          jsonEncode(<String, String>{'order_name': 'S00012'}),
          201,
        );
      });

      final OrderRepositoryImpl repository = OrderRepositoryImpl(
        remote: ApiOrderDataSource(
          client: ApiClient(baseUrl: 'https://api.test', httpClient: httpClient),
        ),
      );

      final String orderName = await repository.submitOrder(
        customerName: 'Ahmed',
        phone: '01000000000',
        address: 'Street',
        city: 'Mansoura',
        items: _items(),
      );

      expect(orderName, 'S00012');
    });

    test('turns an API error into a failure', () async {
      final MockClient httpClient = MockClient(
        (http.Request request) async =>
            http.Response(jsonEncode(<String, String>{'error': 'nope'}), 500),
      );

      final OrderRepositoryImpl repository = OrderRepositoryImpl(
        remote: ApiOrderDataSource(
          client: ApiClient(baseUrl: 'https://api.test', httpClient: httpClient),
        ),
      );

      expect(
        repository.submitOrder(
          customerName: 'Ahmed',
          phone: '01000000000',
          address: 'Street',
          city: 'Mansoura',
          items: _items(),
        ),
        throwsA(isA<Failure>()),
      );
    });
  });
}
