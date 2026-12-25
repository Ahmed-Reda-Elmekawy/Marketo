import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:marketo/features/cart/presentation/cubit/cart_state.dart';
import 'package:marketo/core/data/local_store.dart';
import 'package:marketo/features/catalog/domain/entities/product.dart';

const Product _product = Product(
  id: 'p1',
  categoryId: 'electronics',
  nameEn: 'Earbuds',
  nameAr: 'سماعات',
  descriptionEn: 'Demo product',
  descriptionAr: 'منتج تجريبي',
  price: 100,
  emoji: '🎧',
);

void main() {
  setUp(() async {
    await LocalStore.instance.clear();
  });

  group('CartCubit', () {
    test('adds a product and totals its price', () {
      final CartCubit cubit = CartCubit();
      cubit.add(_product);

      expect(cubit.state.items.length, 1);
      expect(cubit.state.subtotal, 100);
      expect(cubit.state.itemCount, 1);
    });

    test('increments an existing line instead of duplicating it', () {
      final CartCubit cubit = CartCubit();
      cubit.add(_product);
      cubit.add(_product);

      expect(cubit.state.items.length, 1);
      expect(cubit.state.itemCount, 2);
      expect(cubit.state.subtotal, 200);
    });

    test('decrementing the last unit removes the line', () {
      final CartCubit cubit = CartCubit();
      cubit.add(_product);
      cubit.decrement('p1');

      expect(cubit.state.isEmpty, isTrue);
      expect(cubit.state.total, 0);
    });

    test('applies shipping below the free-shipping threshold', () {
      final CartCubit cubit = CartCubit();
      cubit.add(_product);

      expect(cubit.state.shipping, CartState.shippingFee);
      expect(cubit.state.total, 100 + CartState.shippingFee);
    });
  });
}
