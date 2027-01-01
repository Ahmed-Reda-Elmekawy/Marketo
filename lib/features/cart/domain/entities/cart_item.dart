import '../../../catalog/domain/entities/product.dart';

/// A product in the cart with its quantity.
class CartItem {
  const CartItem({
    required this.product,
    required this.quantity,
    this.variantLabel = '',
  });

  final Product product;
  final int quantity;

  /// Chosen variant, such as "Size: M", when the product has variants.
  final String variantLabel;

  double get lineTotal => product.price * quantity;

  CartItem copyWith({int? quantity}) => CartItem(
        product: product,
        quantity: quantity ?? this.quantity,
        variantLabel: variantLabel,
      );
}
