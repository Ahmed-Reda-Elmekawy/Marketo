import '../../../../core/error/error_mapper.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';

enum CatalogStatus { initial, loading, ready, error }

class CatalogState {
  const CatalogState({
    this.status = CatalogStatus.initial,
    this.categories = const <Category>[],
    this.products = const <Product>[],
    this.selectedCategoryId,
    this.query = '',
    this.errorKind,
  });

  final CatalogStatus status;
  final List<Category> categories;
  final List<Product> products;
  final String? selectedCategoryId;
  final String query;
  final AppErrorKind? errorKind;

  /// Products after the category chip and the search field are applied.
  List<Product> get visibleProducts {
    final String needle = query.trim().toLowerCase();
    return products.where((Product product) {
      final bool matchesCategory = selectedCategoryId == null ||
          selectedCategoryId!.isEmpty ||
          product.categoryId == selectedCategoryId;
      if (!matchesCategory) {
        return false;
      }
      if (needle.isEmpty) {
        return true;
      }
      return product.nameEn.toLowerCase().contains(needle) ||
          product.nameAr.contains(needle);
    }).toList(growable: false);
  }

  CatalogState copyWith({
    CatalogStatus? status,
    List<Category>? categories,
    List<Product>? products,
    String? selectedCategoryId,
    bool clearCategory = false,
    String? query,
    AppErrorKind? errorKind,
  }) {
    return CatalogState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      products: products ?? this.products,
      selectedCategoryId: clearCategory
          ? null
          : (selectedCategoryId ?? this.selectedCategoryId),
      query: query ?? this.query,
      errorKind: errorKind ?? this.errorKind,
    );
  }
}
