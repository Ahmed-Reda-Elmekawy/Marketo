import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../catalog/domain/entities/product.dart';
import '../../domain/entities/cart_item.dart';
import 'cart_state.dart';

/// Cart state for the shopping session, persisted in memory while the app
/// runs. Shipping is 25 EGP and free above 1,000 EGP.
class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState());

  void add(Product product, {int quantity = 1, String variantLabel = ''}) {
    final List<CartItem> items = List<CartItem>.of(state.items);
    final int index = items.indexWhere(
      (CartItem item) =>
          item.product.id == product.id &&
          item.variantLabel == variantLabel,
    );
    if (index == -1) {
      items.add(
        CartItem(
          product: product,
          quantity: quantity,
          variantLabel: variantLabel,
        ),
      );
    } else {
      items[index] = items[index].copyWith(
        quantity: items[index].quantity + quantity,
      );
    }
    emit(CartState(items: items));
  }

  void increment(String productId) {
    final List<CartItem> items = List<CartItem>.of(state.items);
    final int index =
        items.indexWhere((CartItem item) => item.product.id == productId);
    if (index == -1) {
      return;
    }
    items[index] = items[index].copyWith(quantity: items[index].quantity + 1);
    emit(CartState(items: items));
  }

  void decrement(String productId) {
    final List<CartItem> items = List<CartItem>.of(state.items);
    final int index =
        items.indexWhere((CartItem item) => item.product.id == productId);
    if (index == -1) {
      return;
    }
    if (items[index].quantity <= 1) {
      items.removeAt(index);
    } else {
      items[index] = items[index].copyWith(quantity: items[index].quantity - 1);
    }
    emit(CartState(items: items));
  }

  void remove(String productId) {
    emit(
      CartState(
        items: state.items
            .where((CartItem item) => item.product.id != productId)
            .toList(growable: false),
      ),
    );
  }

  void clear() => emit(const CartState());
}
