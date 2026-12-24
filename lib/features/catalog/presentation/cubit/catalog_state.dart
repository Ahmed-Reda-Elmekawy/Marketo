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
    this.errorMessage,
    this.minPrice,
    this.maxPrice,
    this.bestSellers = false,
    this.newArrivals = false,
    this.offline = false,
  });

  final CatalogStatus status;
  final List<Category> categories;
  final List<Product> products;
  final String? selectedCategoryId;
  final String query;
  final String? errorMessage;
  final double? minPrice;
  final double? maxPrice;
  final bool bestSellers;
  final bool newArrivals;

  /// The API did not answer, so the catalogue on screen is the saved copy.
  final bool offline;

  /// Number of active filter facets (category excluded: chips handle that).
  int get activeFilterCount {
    int count = 0;
    if (minPrice != null || maxPrice != null) {
      count++;
    }
    if (bestSellers) {
      count++;
    }
    if (newArrivals) {
      count++;
    }
    return count;
  }

  /// Odoo products carrying a compare-at price, best discount first (8 max).
  List<Product> get offers {
    final List<Product> discounted = products
        .where(
          (Product product) =>
              product.comparePrice != null &&
              product.comparePrice! > product.price,
        )
        .toList();
    discounted.sort(
      (Product a, Product b) => _discountOf(b).compareTo(_discountOf(a)),
    );
    return discounted.take(8).toList(growable: false);
  }

  double _discountOf(Product product) =>
      (product.comparePrice! - product.price) / product.comparePrice!;

  /// Products after chips, search, price range and merchandising order.
  List<Product> get visibleProducts {
    final String needle = query.trim().toLowerCase();
    final List<Product> filtered = products.where((Product product) {
      final bool matchesCategory = selectedCategoryId == null ||
          selectedCategoryId!.isEmpty ||
          product.categoryId == selectedCategoryId;
      if (!matchesCategory) {
        return false;
      }
      if (minPrice != null && product.price < minPrice!) {
        return false;
      }
      if (maxPrice != null && product.price > maxPrice!) {
        return false;
      }
      if (needle.isEmpty) {
        return true;
      }
      return product.nameEn.toLowerCase().contains(needle) ||
          product.nameAr.toLowerCase().contains(needle) ||
          product.sku.toLowerCase().contains(needle) ||
          product.descriptionAr.toLowerCase().contains(needle) ||
          product.descriptionEn.toLowerCase().contains(needle);
    }).toList();

    if (bestSellers) {
      filtered.sort((Product a, Product b) {
        final int byRating = (b.rating ?? 0).compareTo(a.rating ?? 0);
        if (byRating != 0) {
          return byRating;
        }
        return (b.reviews ?? 0).compareTo(a.reviews ?? 0);
      });
    } else if (newArrivals) {
      filtered.sort((Product a, Product b) {
        final double ai = double.tryParse(a.id) ?? 0;
        final double bi = double.tryParse(b.id) ?? 0;
        return bi.compareTo(ai);
      });
    }
    return List<Product>.unmodifiable(filtered);
  }

  CatalogState copyWith({
    CatalogStatus? status,
    List<Category>? categories,
    List<Product>? products,
    String? selectedCategoryId,
    bool clearCategory = false,
    String? query,
    String? errorMessage,
    bool clearError = false,
    double? minPrice,
    bool clearMinPrice = false,
    double? maxPrice,
    bool clearMaxPrice = false,
    bool? bestSellers,
    bool? newArrivals,
    bool? offline,
  }) {
    return CatalogState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      products: products ?? this.products,
      selectedCategoryId: clearCategory
          ? null
          : (selectedCategoryId ?? this.selectedCategoryId),
      query: query ?? this.query,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      minPrice: clearMinPrice ? null : (minPrice ?? this.minPrice),
      maxPrice: clearMaxPrice ? null : (maxPrice ?? this.maxPrice),
      bestSellers: bestSellers ?? this.bestSellers,
      newArrivals: newArrivals ?? this.newArrivals,
      offline: offline ?? this.offline,
    );
  }
}
