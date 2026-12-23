import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import 'catalog_remote_data_source.dart';

/// Odoo catalog source.
///
/// Structure only: the app ships on the bundled demo catalog. The real
/// connection is added after the demo, over a read path that needs no stored
/// credentials (see docs/ARCHITECTURE.md). Every call fails until then, which
/// makes the repository keep using the demo data.
class OdooCatalogDataSource implements CatalogRemoteDataSource {
  const OdooCatalogDataSource({required this.baseUrl});

  final String baseUrl;

  @override
  Future<List<Category>> fetchCategories() async {
    throw UnimplementedError('Odoo catalog source is not connected yet');
  }

  @override
  Future<List<Product>> fetchProducts() async {
    throw UnimplementedError('Odoo catalog source is not connected yet');
  }
}
