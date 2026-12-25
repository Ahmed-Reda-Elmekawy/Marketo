import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/features/catalog/data/datasources/bundled_catalog_data_source.dart';

const String _payload = '''
{
  "currency": "EGP",
  "count": 2,
  "products": [
    {
      "id": 1,
      "sku": "SKU-1",
      "name_ar": "سماعة",
      "name_en": "Earbuds",
      "description_ar": "وصف عربي",
      "price": 840.0,
      "category_ar": "إلكترونيات",
      "category_en": "Electronics",
      "image_url": "https://media.test/1.jpg"
    },
    {
      "id": 2,
      "sku": "SKU-2",
      "name_ar": "قلاية",
      "name_en": "Air Fryer",
      "description_ar": "وصف عربي",
      "price": 3200.0,
      "category_ar": "المنزل",
      "category_en": "Home",
      "image_url": "https://media.test/2.jpg"
    }
  ]
}
''';

void main() {
  test('parses the bundled catalog and derives the categories', () async {
    final BundledCatalogDataSource source = BundledCatalogDataSource(
      loader: () async => _payload,
    );

    final products = await source.fetchProducts();
    final categories = await source.fetchCategories();

    expect(products.length, 2);
    expect(products.first.nameAr, 'سماعة');
    expect(products.first.price, 840);
    expect(products.first.oldPrice, isNull);
    expect(products.first.categoryId, 'Electronics');
    expect(products.first.imageUrl, 'https://media.test/1.jpg');
    expect(categories.length, 2);
    expect(
      categories.map((category) => category.nameEn).toList(),
      containsAll(<String>['Electronics', 'Home']),
    );
  });

  test('parses the payload once for repeated reads', () async {
    int loads = 0;
    final BundledCatalogDataSource source = BundledCatalogDataSource(
      loader: () async {
        loads++;
        return _payload;
      },
    );

    await source.fetchProducts();
    await source.fetchCategories();
    await source.fetchProducts();

    expect(loads, 1);
  });

  test('rejects a payload without products', () async {
    final BundledCatalogDataSource source = BundledCatalogDataSource(
      loader: () async => jsonEncode(<String, dynamic>{'count': 0}),
    );

    expect(source.fetchProducts(), throwsA(isA<FormatException>()));
  });
}
