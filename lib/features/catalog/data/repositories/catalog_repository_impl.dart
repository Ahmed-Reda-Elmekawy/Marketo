import '../../../../core/error/failures.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../datasources/bundled_catalog_data_source.dart';
import '../datasources/catalog_remote_data_source.dart';
import '../datasources/demo_catalog_data_source.dart';

/// Catalog repository.
///
/// Source order: the Marketo API worker when one is configured, then the real
/// catalog bundled in the app, then the small demo set. Every step down is a
/// fallback, so the app always has products to show.
class CatalogRepositoryImpl implements CatalogRepository {
  CatalogRepositoryImpl({
    required DemoCatalogDataSource demoDataSource,
    required BundledCatalogDataSource bundledDataSource,
    CatalogRemoteDataSource? remoteDataSource,
  })  : _demoDataSource = demoDataSource,
        _bundledDataSource = bundledDataSource,
        _remoteDataSource = remoteDataSource;

  final DemoCatalogDataSource _demoDataSource;
  final BundledCatalogDataSource _bundledDataSource;
  final CatalogRemoteDataSource? _remoteDataSource;

  bool _remoteDown = false;

  @override
  bool get isRemoteDown => _remoteDown;

  @override
  Future<List<Category>> getCategories() async {
    final CatalogRemoteDataSource? remote = _remoteDataSource;
    if (remote != null) {
      try {
        final List<Category> categories = await remote.fetchCategories();
        if (categories.isNotEmpty) {
          _remoteDown = false;
          return categories;
        }
      } catch (_) {
        _remoteDown = true;
        // Fall through to the bundled catalog.
      }
    }
    try {
      final List<Category> categories = await _bundledDataSource.fetchCategories();
      if (categories.isNotEmpty) {
        return categories;
      }
    } catch (_) {
      // Fall through to the demo catalog.
    }
    return _demoDataSource.fetchCategories();
  }

  @override
  Future<List<Product>> getProducts({String? categoryId}) async {
    final List<Product> products = await _allProducts();
    if (categoryId == null || categoryId.isEmpty) {
      return products;
    }
    return products
        .where((Product product) => product.categoryId == categoryId)
        .toList(growable: false);
  }

  Future<List<Product>> _allProducts() async {
    final CatalogRemoteDataSource? remote = _remoteDataSource;
    if (remote != null) {
      try {
        final List<Product> products = await remote.fetchProducts();
        if (products.isNotEmpty) {
          _remoteDown = false;
          return products;
        }
      } catch (_) {
        _remoteDown = true;
        // Fall through to the bundled catalog.
      }
    }
    try {
      final List<Product> products = await _bundledDataSource.fetchProducts();
      if (products.isNotEmpty) {
        return products;
      }
    } catch (_) {
      // Fall through to the demo catalog.
    }
    return _demoDataSource.fetchProducts();
  }

  @override
  Future<Product?> getProductById(String id) async {
    final CatalogRemoteDataSource? remote = _remoteDataSource;
    if (remote != null) {
      try {
        final Product? detail = await remote.fetchProduct(id);
        if (detail != null) {
          return detail;
        }
      } catch (_) {
        _remoteDown = true;
        // Fall back to the catalogue list.
      }
    }
    try {
      for (final Product product in await _allProducts()) {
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
