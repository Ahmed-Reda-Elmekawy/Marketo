import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/data/local_store.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../domain/entities/cart_item.dart';
import 'cart_state.dart';

/// Cart state for the shopping session. The cart is saved on the device after
/// every change, so it comes back exactly as it was when the app reopens.
/// Shipping is 25 EGP and free above 1,000 EGP.
class CartCubit extends Cubit<CartState> {
  CartCubit({LocalStore? store})
      : _store = store ?? LocalStore.instance,
        super(const CartState()) {
    _restore();
  }

  final LocalStore _store;

  void _restore() {
    final List<dynamic> rows = _store.getJsonList(StoreKeys.cart);
    if (rows.isEmpty) {
      return;
    }
    final List<CartItem> items = <CartItem>[];
    for (final Object? row in rows) {
      if (row is! Map<String, dynamic>) {
        continue;
      }
      final Object? rawProduct = row['product'];
      final Object? rawQuantity = row['quantity'];
      if (rawProduct is! Map<String, dynamic>) {
        continue;
      }
      final int quantity = rawQuantity is int && rawQuantity > 0
          ? rawQuantity
          : 1;
      items.add(
        CartItem(product: Product.fromJson(rawProduct), quantity: quantity),
      );
    }
    if (items.isNotEmpty) {
      emit(CartState(items: items));
    }
  }

  void _persist(CartState next) {
    _store.setJson(
      StoreKeys.cart,
      next.items
          .map(
            (CartItem item) => <String, Object?>{
              'product': item.product.toJson(),
              'quantity': item.quantity,
            },
          )
          .toList(growable: false),
    );
  }

  void _emitItems(List<CartItem> items) {
    final CartState next = CartState(items: items);
    emit(next);
    _persist(next);
  }

  void add(Product product, {int quantity = 1}) {
    final List<CartItem> items = List<CartItem>.of(state.items);
    final int index = items.indexWhere(
      (CartItem item) => item.product.id == product.id,
    );
    if (index == -1) {
      items.add(CartItem(product: product, quantity: quantity));
    } else {
      items[index] = items[index].copyWith(
        quantity: items[index].quantity + quantity,
      );
    }
    _emitItems(items);
  }

  void increment(String productId) {
    final List<CartItem> items = List<CartItem>.of(state.items);
    final int index =
        items.indexWhere((CartItem item) => item.product.id == productId);
    if (index == -1) {
      return;
    }
    items[index] = items[index].copyWith(quantity: items[index].quantity + 1);
    _emitItems(items);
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
    _emitItems(items);
  }

  void remove(String productId) {
    _emitItems(
      state.items
          .where((CartItem item) => item.product.id != productId)
          .toList(growable: false),
    );
  }

  void clear() => _emitItems(const <CartItem>[]);
}
