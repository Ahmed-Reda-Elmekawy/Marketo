import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/catalog_repository.dart';
import 'catalog_state.dart';

/// Loads the catalog and applies the category and search filters locally.
class CatalogCubit extends Cubit<CatalogState> {
  CatalogCubit(this._repository) : super(const CatalogState());

  final CatalogRepository _repository;

  Future<void> loadCatalog() async {
    emit(state.copyWith(status: CatalogStatus.loading, errorMessage: null));
    try {
      final List<Category> categories = await _repository.getCategories();
      final List<Product> products = await _repository.getProducts();
      emit(
        state.copyWith(
          status: CatalogStatus.ready,
          categories: categories,
          products: products,
        ),
      );
    } on Failure catch (failure) {
      emit(
        state.copyWith(
          status: CatalogStatus.error,
          errorMessage: failure.message,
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

  Product? productById(String id) {
    for (final Product product in state.products) {
      if (product.id == id) {
        return product;
      }
    }
    return null;
  }

  List<Product> relatedTo(Product product, {int limit = 2}) {
    return state.products
        .where(
          (Product item) =>
              item.categoryId == product.categoryId && item.id != product.id,
        )
        .take(limit)
        .toList(growable: false);
  }
}
