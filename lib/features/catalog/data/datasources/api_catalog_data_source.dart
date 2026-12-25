import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import 'catalog_remote_data_source.dart';

/// Reads the catalogue from the Marketo API worker.
class ApiCatalogDataSource implements CatalogRemoteDataSource {
  ApiCatalogDataSource({required this.client});

  final ApiClient client;

  @override
  Future<List<Category>> fetchCategories() async {
    final Object? payload = await client.get('/categories');
    if (payload is! List) {
      throw ParsingException('Unexpected categories payload');
    }
    return payload
        .whereType<Map<String, dynamic>>()
        .map(
          (Map<String, dynamic> row) => Category(
            id: '${row['id']}',
            nameEn: '${row['name_en'] ?? row['name'] ?? ''}'.trim(),
            nameAr: '${row['name_ar'] ?? row['name'] ?? ''}'.trim(),
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<Product?> fetchProduct(String id) async {
    final Object? payload = await client.get('/product?id=$id');
    if (payload is! Map<String, dynamic>) {
      throw ParsingException('Unexpected product payload');
    }
    return _toProduct(payload);
  }

  @override
  Future<List<Product>> fetchProducts() async {
    final Object? payload = await client.get('/products');
    if (payload is! List) {
      throw ParsingException('Unexpected products payload');
    }
    return payload
        .whereType<Map<String, dynamic>>()
        .map(_toProduct)
        .toList(growable: false);
  }

  List<String> _stringList(Object? value) {
    if (value is! List) {
      return const <String>[];
    }
    return value
        .where((Object? item) => item != null)
        .map((Object? item) => '$item'.trim())
        .where((String item) => item.isNotEmpty)
        .toList(growable: false);
  }

  double? _toMoney(Object? value) {
    if (value is num && value > 0) {
      return value.toDouble();
    }
    return null;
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
      descriptionLongEn: '${row['description_long_en'] ?? ''}'.trim(),
      descriptionLongAr: '${row['description_long_ar'] ?? ''}'.trim(),
      images: _stringList(row['images']),
      sizes: _stringList(row['sizes']),
      colors: _stringList(row['colors']),
      attributes: _stringList(row['attributes']),
      price: cost,
      comparePrice: _toMoney(row['compare_price']),
      oldPrice: null,
      cost: cost,
      sku: '${row['sku'] ?? ''}'.trim(),
      imageUrl: '${row['image_url'] ?? ''}',
    );
  }
}
