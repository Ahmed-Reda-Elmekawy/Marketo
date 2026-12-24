import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/product_meta.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import 'catalog_remote_data_source.dart';

/// Reads the catalogue from the Marketo API worker.
class ApiCatalogDataSource implements CatalogRemoteDataSource {
  const ApiCatalogDataSource({required this.client});

  final ApiClient client;

  @override
  Future<List<Category>> fetchCategories() async {
    final Object? payload = await client.get('/categories');
    if (payload is! List) {
      throw const ParsingException('Unexpected categories payload');
    }
    return payload
        .whereType<Map<String, dynamic>>()
        .map(
          (Map<String, dynamic> row) => Category(
            id: '${row['id']}',
            nameEn: '${row['name'] ?? ''}'.trim(),
            nameAr: '${row['name'] ?? ''}'.trim(),
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<List<Product>> fetchProducts() async {
    final Object? payload = await client.get('/products');
    if (payload is! List) {
      throw const ParsingException('Unexpected products payload');
    }
    return payload
        .whereType<Map<String, dynamic>>()
        .map(_toProduct)
        .toList(growable: false);
  }

  Product _toProduct(Map<String, dynamic> row) {
    final Object? rawPrice = row['price'];
    final double cost = rawPrice is num ? rawPrice.toDouble() : 0;
    final String id = '${row['id']}';
    final String name = '${row['name'] ?? ''}'.trim();
    final Object? category = row['category'];
    return Product(
      id: id,
      categoryId: category == null ? '' : '$category',
      nameEn: '${row['name_en'] ?? name}'.trim(),
      nameAr: '${row['name_ar'] ?? name}'.trim(),
      descriptionEn: '${row['description_short_en'] ?? row['description'] ?? ''}'.trim(),
      descriptionAr: '${row['description_short_ar'] ?? row['description'] ?? ''}'.trim(),
      price: cost,
      oldPrice: null,
      cost: cost,
      sku: '${row['sku'] ?? ''}'.trim(),
      imageUrl: '${row['image_url'] ?? ''}',
      rating: ratingFor(id),
      reviews: reviewCountFor(id),
    );
  }
}
