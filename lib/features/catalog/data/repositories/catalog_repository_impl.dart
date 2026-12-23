import '../../../../core/error/failures.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../datasources/catalog_remote_data_source.dart';
import '../datasources/demo_catalog_data_source.dart';

/// Catalog repository.
///
/// Tries the remote source first when one is configured, and falls back to
/// the bundled demo catalog so the app always has something to show. That
/// fallback is what keeps the demo working with no internet.
class CatalogRepositoryImpl implements CatalogRepository {
  CatalogRepositoryImpl({
    required DemoCatalogDataSource demoDataSource,
    CatalogRemoteDataSource? remoteDataSource,
  })  : _demoDataSource = demoDataSource,
        _remoteDataSource = remoteDataSource;

  final DemoCatalogDataSource _demoDataSource;
  final CatalogRemoteDataSource? _remoteDataSource;

  @override
  Future<List<Category>> getCategories() async {
    final CatalogRemoteDataSource? remote = _remoteDataSource;
    if (remote != null) {
      try {
        return await remote.fetchCategories();
      } catch (_) {
        // Fall through to the bundled catalog.
      }
    }
    return _demoDataSource.fetchCategories();
  }

  @override
  Future<List<Product>> getProducts({String? categoryId}) async {
    List<Product> products;
    final CatalogRemoteDataSource? remote = _remoteDataSource;
    if (remote != null) {
      try {
        products = await remote.fetchProducts();
      } catch (_) {
        products = await _demoDataSource.fetchProducts();
      }
    } else {
      products = await _demoDataSource.fetchProducts();
    }

    if (categoryId == null || categoryId.isEmpty) {
      return products;
    }
    return products
        .where((Product product) => product.categoryId == categoryId)
        .toList(growable: false);
  }

  @override
  Future<Product?> getProductById(String id) async {
    try {
      final List<Product> products = await getProducts();
      for (final Product product in products) {
        if (product.id == id) {
          return product;
        }
      }
      return null;
    } on Failure catch (failure) {
      throw CacheFailure(failure.message);
    }
  }
}
