import '../entities/category.dart';
import '../entities/product.dart';

/// Contract the presentation layer depends on. Implementations decide
/// whether the data comes from Odoo, a remote API or the bundled demo set.
abstract interface class CatalogRepository {
  Future<List<Category>> getCategories();

  Future<List<Product>> getProducts({String? categoryId});

  Future<Product?> getProductById(String id);

  /// True when the last catalogue load fell back because the API failed.
  bool get isRemoteDown;
}
