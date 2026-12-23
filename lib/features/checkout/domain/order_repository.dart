import '../../cart/domain/entities/cart_item.dart';

/// Contract for submitting an order.
abstract interface class OrderRepository {
  Future<String> submitOrder({
    required String customerName,
    required String phone,
    required String address,
    required String city,
    required List<CartItem> items,
    String paymentMethod,
  });
}
