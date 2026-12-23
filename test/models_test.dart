import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/features/cart/data/models/cart_item_model.dart';
import 'package:marketo/features/catalog/data/models/category_model.dart';
import 'package:marketo/features/catalog/data/models/product_model.dart';
import 'package:marketo/features/checkout/data/models/address_model.dart';
import 'package:marketo/features/checkout/data/models/order_model.dart';

/// Recorded payloads, kept verbatim so the parser is tested against what the
/// API actually sends.
const String _productJson = '''
{
  "id": 12,
  "name": "Wireless Earbuds Pro",
  "price": 1299,
  "image_url": "https://cdn.example.test/product.template/12/image_512",
  "category": 3,
  "sku": "SKU-1"
}
''';

const String _categoryJson = '{"id": 3, "name": "Electronics"}';

const String _orderJson = '{"order_name": "S00042", "total": 1615, "status": "sale"}';

void main() {
  group('ProductModel', () {
    test('parses the recorded product payload', () {
      final ProductModel model = ProductModel.fromJson(
        jsonDecode(_productJson) as Map<String, dynamic>,
      );

      expect(model.id, '12');
      expect(model.name, 'Wireless Earbuds Pro');
      expect(model.price, 1299);
      expect(model.categoryId, '3');
      expect(model.sku, 'SKU-1');
      expect(model.imageUrl, contains('/web/image') == false, isTrue);
    });

    test('maps to the domain entity with the name as both languages', () {
      final ProductModel model = ProductModel.fromJson(
        jsonDecode(_productJson) as Map<String, dynamic>,
      );
      final product = model.toEntity();

      expect(product.id, '12');
      expect(product.nameAr, 'Wireless Earbuds Pro');
      expect(product.nameEn, 'Wireless Earbuds Pro');
      expect(product.price, 1299);
    });

    test('survives a missing price and a string id', () {
      final ProductModel model = ProductModel.fromJson(
        <String, dynamic>{'id': 'a1', 'name': 'Item'},
      );

      expect(model.price, 0);
      expect(model.id, 'a1');
    });

    test('round-trips through json', () {
      final ProductModel model = ProductModel.fromJson(
        jsonDecode(_productJson) as Map<String, dynamic>,
      );
      final ProductModel again = ProductModel.fromJson(model.toJson());

      expect(again, model);
    });
  });

  group('CategoryModel', () {
    test('parses the recorded category payload', () {
      final CategoryModel model = CategoryModel.fromJson(
        jsonDecode(_categoryJson) as Map<String, dynamic>,
      );
      final category = model.toEntity();

      expect(model.id, '3');
      expect(category.nameEn, 'Electronics');
      expect(category.nameAr, 'Electronics');
    });

    test('keeps a bilingual payload apart', () {
      final CategoryModel model = CategoryModel.fromJson(
        <String, dynamic>{'id': 7, 'name_ar': 'إلكترونيات', 'name_en': 'Electronics'},
      );

      expect(model.toEntity().nameAr, 'إلكترونيات');
      expect(model.toEntity().nameEn, 'Electronics');
    });
  });

  group('CartItemModel', () {
    test('serialises a line for the order request', () {
      const CartItemModel line = CartItemModel(productId: 12, quantity: 2);

      expect(line.toJson(), <String, dynamic>{'product_id': 12, 'qty': 2});
      expect(CartItemModel.fromJson(line.toJson()), line);
    });

    test('defaults the quantity when the payload omits it', () {
      final CartItemModel line =
          CartItemModel.fromJson(<String, dynamic>{'product_id': 9});

      expect(line.quantity, 1);
    });
  });

  group('AddressModel', () {
    test('round-trips and drops empty notes', () {
      const AddressModel address = AddressModel(
        name: 'Ahmed',
        phone: '01000000000',
        address: '12 El Gomhoria',
        city: 'Mansoura',
      );

      expect(address.toJson().containsKey('notes'), isFalse);
      expect(AddressModel.fromJson(address.toJson()), address);
    });
  });

  group('OrderModel', () {
    test('parses the recorded order response', () {
      final OrderModel order = OrderModel.fromJson(
        jsonDecode(_orderJson) as Map<String, dynamic>,
      );

      expect(order.orderName, 'S00042');
      expect(order.total, 1615);
      expect(order.isValid, isTrue);
    });

    test('rejects a response without an order name', () {
      final OrderModel order =
          OrderModel.fromJson(<String, dynamic>{'total': 100});

      expect(order.isValid, isFalse);
    });
  });
}
