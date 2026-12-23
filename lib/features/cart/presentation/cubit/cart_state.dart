import '../../domain/entities/cart_item.dart';

class CartState {
  const CartState({this.items = const <CartItem>[]});

  final List<CartItem> items;

  static const double shippingFee = 60;
  static const double freeShippingThreshold = 1500;

  bool get isEmpty => items.isEmpty;

  int get itemCount =>
      items.fold<int>(0, (int sum, CartItem item) => sum + item.quantity);

  double get subtotal => items.fold<double>(
        0,
        (double sum, CartItem item) => sum + item.lineTotal,
      );

  double get shipping {
    if (items.isEmpty || subtotal >= freeShippingThreshold) {
      return 0;
    }
    return shippingFee;
  }

  double get total => subtotal + shipping;
}
