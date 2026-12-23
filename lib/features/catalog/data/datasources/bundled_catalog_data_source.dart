import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import 'catalog_remote_data_source.dart';

/// The real Marketo catalog shipped inside the app.
///
/// The file holds the published products with their Arabic and English names,
/// prices, categories and image URLs, so the app opens with real data even
/// with no backend and no connection.
class BundledCatalogDataSource implements CatalogRemoteDataSource {
  BundledCatalogDataSource({Future<String> Function()? loader})
      : _loader = loader ?? _loadFromAssets;

  static const String assetPath = 'assets/catalog/marketo_catalog.json';

  final Future<String> Function() _loader;
  Future<_BundledCatalog>? _parsed;

  static Future<String> _loadFromAssets() => rootBundle.loadString(assetPath);

  Future<_BundledCatalog> _catalog() => _parsed ??= _parse();

  Future<_BundledCatalog> _parse() async {
    final String raw = await _loader();
    final Object? decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Unexpected catalog payload');
    }
    final Object? rows = decoded['products'];
    if (rows is! List) {
      throw const FormatException('Catalog has no products list');
    }

    final List<Product> products = <Product>[];
    final Map<String, Category> categories = <String, Category>{};

    for (final Object? row in rows) {
      if (row is! Map<String, dynamic>) {
        continue;
      }
      final String categoryEn = '${row['category_en'] ?? ''}'.trim();
      final String categoryAr = '${row['category_ar'] ?? ''}'.trim();
      final String categoryId = categoryEn.isNotEmpty
          ? categoryEn
          : (categoryAr.isNotEmpty ? categoryAr : 'Uncategorized');
      if (!categories.containsKey(categoryId)) {
        categories[categoryId] = Category(
          id: categoryId,
          nameEn: categoryEn.isEmpty ? categoryId : categoryEn,
          nameAr: categoryAr.isEmpty ? categoryId : categoryAr,
        );
      }

      final Object? price = row['price'];
      products.add(
        Product(
          id: '${row['id']}',
          categoryId: categoryId,
          nameEn: '${row['name_en'] ?? ''}'.trim(),
          nameAr: '${row['name_ar'] ?? ''}'.trim(),
          descriptionEn: '${row['description_ar'] ?? ''}'.trim(),
          descriptionAr: '${row['description_ar'] ?? ''}'.trim(),
          price: price is num ? price.toDouble() : 0,
          imageUrl: '${row['image_url'] ?? ''}',
        ),
      );
    }

    return _BundledCatalog(
      products: products,
      categories: categories.values.toList(growable: false),
    );
  }

  @override
  Future<List<Category>> fetchCategories() async => (await _catalog()).categories;

  @override
  Future<List<Product>> fetchProducts() async => (await _catalog()).products;
}

class _BundledCatalog {
  const _BundledCatalog({required this.products, required this.categories});

  final List<Product> products;
  final List<Category> categories;
}
