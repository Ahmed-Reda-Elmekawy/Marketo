import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../cart/domain/entities/cart_item.dart';

/// Sends the order to the Marketo API worker, which creates the partner and
/// the sales order in Odoo.
class ApiOrderDataSource {
  ApiOrderDataSource({required this.client});

  final ApiClient client;

  Future<String> createOrder({
    required String customerName,
    required String phone,
    required String address,
    required String city,
    required String paymentMethod,
    required List<CartItem> items,
  }) async {
    final Object? payload = await client.post('/orders', <String, dynamic>{
      'customer': <String, dynamic>{
        'name': customerName,
        'phone': phone,
        'address': address,
        'city': city,
      },
      'items': <dynamic>[
        for (final CartItem item in items)
          <String, dynamic>{
            'product_id': int.tryParse(item.product.id) ?? 0,
            'qty': item.quantity,
            'price': item.product.price,
          },
      ],
      'payment_method': paymentMethod,
    });

    if (payload is Map<String, dynamic>) {
      final Object? orderName = payload['order_name'];
      if (orderName is String && orderName.isNotEmpty) {
        return orderName;
      }
    }
    throw ParsingException('The API did not return an order number');
  }
}
