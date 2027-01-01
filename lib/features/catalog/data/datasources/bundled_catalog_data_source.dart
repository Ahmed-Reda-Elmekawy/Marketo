import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../../core/utils/pricing.dart';
import '../../../../core/utils/product_meta.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../product_payload.dart';
import 'catalog_remote_data_source.dart';

/// The real Marketo catalogue shipped inside the app.
///
/// The file holds the published products with their Arabic and English names,
/// costs, categories and image URLs, so the app opens with real data even with
/// no backend and no connection. Every displayed price is produced by
/// [Pricing.fromCost] so it stays in step with the pricing rule.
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
      final int previous = categories[categoryId]?.productCount ?? 0;
      categories[categoryId] = Category(
        id: categoryId,
        nameEn: categoryEn.isEmpty ? categoryId : categoryEn,
        nameAr: categoryAr.isEmpty ? categoryId : categoryAr,
        productCount: previous + 1,
      );

      final Object? rawPrice = row['price'];
      final double cost = rawPrice is num ? rawPrice.toDouble() : 0;
      final PricePair price = Pricing.fromCost(cost);
      final String id = '${row['id']}';
      final String nameEn = '${row['name_en'] ?? ''}'.trim();
      final String nameAr = '${row['name_ar'] ?? ''}'.trim();
      products.add(
        Product(
          id: id,
          categoryId: categoryId,
          nameEn: nameEn.isEmpty ? nameAr : nameEn,
          nameAr: nameAr.isEmpty ? nameEn : nameAr,
          descriptionEn: '${row['description_ar'] ?? ''}'.trim(),
          descriptionAr: '${row['description_ar'] ?? ''}'.trim(),
          price: price.finalPrice,
          oldPrice: price.list,
          cost: cost,
          sku: '${row['sku'] ?? ''}'.trim(),
          imageUrl: '${row['image_url'] ?? ''}',
          imageUrls: parseImageUrls(row),
          colors: parseStringList(row['colors']),
          variantGroups: parseVariantGroups(row),
          rating: ratingFor(id),
          reviews: reviewCountFor(id),
        ),
      );
    }

    final List<Category> ordered = categories.values.toList(growable: false)
      ..sort((Category a, Category b) {
        final int byCount = b.productCount.compareTo(a.productCount);
        return byCount != 0 ? byCount : a.nameEn.compareTo(b.nameEn);
      });

    return _BundledCatalog(products: products, categories: ordered);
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
