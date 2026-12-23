import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';

/// Contract every remote catalog source implements.
abstract interface class CatalogRemoteDataSource {
  Future<List<Category>> fetchCategories();

  Future<List<Product>> fetchProducts();
}

/// Odoo source contract.
///
/// Odoo exposes products and categories over its HTTP API; the concrete
/// implementation is wired in the next stage, when the Marketo database is
/// reachable from the app. Until then every call fails and the repository
/// falls back to the bundled demo data.
class OdooCatalogDataSource implements CatalogRemoteDataSource {
  const OdooCatalogDataSource({required this.baseUrl});

  final String baseUrl;

  @override
  Future<List<Category>> fetchCategories() async {
    throw UnimplementedError('Odoo catalog source is not wired yet');
  }

  @override
  Future<List<Product>> fetchProducts() async {
    throw UnimplementedError('Odoo catalog source is not wired yet');
  }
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
}
