import 'package:equatable/equatable.dart';

/// Wire shape of one order line: `{product_id, qty}`.
class CartItemModel extends Equatable {
  const CartItemModel({required this.productId, required this.quantity});

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    final Object? qty = json['qty'];
    final Object? productId = json['product_id'];
    return CartItemModel(
      productId: productId is num ? productId.toInt() : int.tryParse('$productId') ?? 0,
      quantity: qty is num ? qty.toInt() : 1,
    );
  }

  final int productId;
  final int quantity;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'product_id': productId,
        'qty': quantity,
      };

  @override
  List<Object?> get props => <Object?>[productId, quantity];
}
