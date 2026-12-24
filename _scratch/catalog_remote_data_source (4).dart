import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';

/// Contract every remote catalog source implements.
abstract interface class CatalogRemoteDataSource {
  Future<List<Category>> fetchCategories();

  Future<List<Product>> fetchProducts();

  /// One product with its full detail (long description, every image,
  /// sizes and colours) when the source can serve it.
  Future<Product?> fetchProduct(String id);
}

/// Contract for a course/content catalog served by an external API.
///
/// Reserved for the training content surface; same shape as the Odoo source
/// so the presentation layer never changes when it is enabled.
class CourseApiCatalogDataSource implements CatalogRemoteDataSource {
  const CourseApiCatalogDataSource({required this.baseUrl});

  final String baseUrl;

  @override
  Future<List<Category>> fetchCategories() async {
    throw UnimplementedError('Course API catalog source is not wired yet');
  }

  @override
  Future<List<Product>> fetchProducts() async {
    throw UnimplementedError('Course API catalog source is not wired yet');
  }

  @override
  Future<Product?> fetchProduct(String id) async {
    throw UnimplementedError('Course API catalog source is not wired yet');
  }
}
