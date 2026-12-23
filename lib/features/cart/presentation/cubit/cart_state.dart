import '../../domain/entities/cart_item.dart';

class CartState {
  const CartState({this.items = const <CartItem>[]});

  final List<CartItem> items;

  static const double shippingFee = 25;
  static const double freeShippingThreshold = 1000;

  bool get isEmpty => items.isEmpty;

  int get itemCount =>
      items.fold<int>(0, (int sum, CartItem item) => sum + item.quantity);

  double get subtotal => items.fold<double>(
        0,
        (double sum, CartItem item) => sum + item.lineTotal,
      );

  bool get qualifiesForFreeShipping =>
      items.isNotEmpty && subtotal >= freeShippingThreshold;

  double get shipping {
    if (items.isEmpty || qualifiesForFreeShipping) {
      return 0;
    }
    return shippingFee;
  }

  double get total => subtotal + shipping;

  /// How much more is needed for free shipping, 0 when already qualified.
  double get remainingForFreeShipping {
    if (items.isEmpty || qualifiesForFreeShipping) {
      return 0;
    }
    return freeShippingThreshold - subtotal;
  }
}
