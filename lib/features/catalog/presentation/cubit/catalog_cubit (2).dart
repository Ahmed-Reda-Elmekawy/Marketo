import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/catalog_repository.dart';
import 'catalog_state.dart';

/// Loads the catalogue and applies the category, search and filter facets
/// locally so the grid updates without another request.
class CatalogCubit extends Cubit<CatalogState> {
  CatalogCubit(this._repository) : super(const CatalogState());

  final CatalogRepository _repository;

  Future<void> loadCatalog() async {
    emit(
      state.copyWith(
        status: CatalogStatus.loading,
        clearError: true,
      ),
    );
    try {
      final List<Category> rawCategories = await _repository.getCategories();
      final List<Product> products = await _repository.getProducts();
      final List<Category> categories = rawCategories
          .map(
            (Category category) => category.productCount > 0
                ? category
                : category.copyWith(
                    productCount: products
                        .where((Product p) => p.categoryId == category.id)
                        .length,
                  ),
          )
          .toList(growable: false);
      emit(
        state.copyWith(
          status: CatalogStatus.ready,
          categories: categories,
          products: products,
          offline: _repository.isRemoteDown,
          clearError: true,
        ),
      );
    } on Failure catch (failure) {
      emit(
        state.copyWith(
          status: CatalogStatus.error,
          errorMessage: failure.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: CatalogStatus.error,
          errorMessage: 'common.errorBody',
        ),
      );
    }
  }

  void selectCategory(String? categoryId) {
    emit(
      state.copyWith(
        selectedCategoryId: categoryId,
        clearCategory: categoryId == null,
      ),
    );
  }

  void search(String query) {
    emit(state.copyWith(query: query));
  }

  void clearQuery() => emit(state.copyWith(query: ''));

  void applyFilters({
    double? minPrice,
    double? maxPrice,
    bool? bestSellers,
    bool? newArrivals,
    String? categoryId,
    bool updateCategory = true,
  }) {
    emit(
      state.copyWith(
        minPrice: minPrice,
        clearMinPrice: minPrice == null,
        maxPrice: maxPrice,
        clearMaxPrice: maxPrice == null,
        bestSellers: bestSellers ?? false,
        newArrivals: newArrivals ?? false,
        selectedCategoryId: updateCategory ? categoryId : state.selectedCategoryId,
        clearCategory: updateCategory && categoryId == null,
      ),
    );
  }

  void clearFilters() {
    emit(
      state.copyWith(
        clearMinPrice: true,
        clearMaxPrice: true,
        bestSellers: false,
        newArrivals: false,
        clearCategory: true,
      ),
    );
  }

  /// Loads the full product detail; falls back to the catalogue row.
  Future<Product?> loadProductDetail(String id) async {
    try {
      final Product? detail = await _repository.getProductById(id);
      if (detail != null) {
        return detail;
      }
    } catch (_) {
      // Fall through to the row already in the catalogue.
    }
    return productById(id);
  }

  Product? productById(String id) {
    for (final Product product in state.products) {
      if (product.id == id) {
        return product;
      }
    }
    return null;
  }

  Category? categoryById(String id) {
    for (final Category category in state.categories) {
      if (category.id == id) {
        return category;
      }
    }
    return null;
  }

  List<Product> productsInCategory(String? categoryId) {
    if (categoryId == null || categoryId.isEmpty) {
      return state.products;
    }
    return state.products
        .where((Product product) => product.categoryId == categoryId)
        .toList(growable: false);
  }

  List<Product> searchProducts(String query) {
    final String needle = query.trim().toLowerCase();
    if (needle.isEmpty) {
      return const <Product>[];
    }
    return state.products
        .where(
          (Product product) =>
              product.nameEn.toLowerCase().contains(needle) ||
              product.nameAr.toLowerCase().contains(needle) ||
              product.sku.toLowerCase().contains(needle) ||
              product.descriptionAr.toLowerCase().contains(needle) ||
              product.descriptionEn.toLowerCase().contains(needle),
        )
        .toList(growable: false);
  }

  List<Product> relatedTo(Product product, {int limit = 4}) {
    return state.products
        .where(
          (Product item) =>
              item.categoryId == product.categoryId && item.id != product.id,
        )
        .take(limit)
        .toList(growable: false);
  }
}
