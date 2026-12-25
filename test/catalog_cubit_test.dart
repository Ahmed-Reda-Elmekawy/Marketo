import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/features/catalog/domain/entities/category.dart';
import 'package:marketo/features/catalog/domain/entities/product.dart';
import 'package:marketo/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:marketo/features/catalog/presentation/cubit/catalog_cubit.dart';
import 'package:marketo/features/catalog/presentation/cubit/catalog_state.dart';

class _FakeCatalogRepository implements CatalogRepository {
  @override
  bool get isRemoteDown => false;

  @override
  Future<List<Category>> getCategories() async => const <Category>[
        Category(id: 'electronics', nameEn: 'Electronics', nameAr: 'إلكترونيات'),
        Category(id: 'home', nameEn: 'Home', nameAr: 'المنزل'),
      ];

  @override
  Future<Product?> getProductById(String id) async => null;

  @override
  Future<List<Product>> getProducts({String? categoryId}) async =>
      const <Product>[
        Product(
          id: 'p1',
          categoryId: 'electronics',
          nameEn: 'Earbuds',
          nameAr: 'سماعات',
          descriptionEn: 'Demo product',
          descriptionAr: 'منتج تجريبي',
          price: 100,
        ),
        Product(
          id: 'p2',
          categoryId: 'home',
          nameEn: 'Air Fryer',
          nameAr: 'قلاية',
          descriptionEn: 'Demo product',
          descriptionAr: 'منتج تجريبي',
          price: 200,
        ),
      ];
}

void main() {
  group('CatalogCubit', () {
    test('loads categories and products', () async {
      final CatalogCubit cubit = CatalogCubit(_FakeCatalogRepository());
      await cubit.loadCatalog();

      expect(cubit.state.status, CatalogStatus.ready);
      expect(cubit.state.categories.length, 2);
      expect(cubit.state.products.length, 2);
      expect(cubit.state.visibleProducts.length, 2);
    });

    test('filters by category', () async {
      final CatalogCubit cubit = CatalogCubit(_FakeCatalogRepository());
      await cubit.loadCatalog();
      cubit.selectCategory('home');

      expect(cubit.state.visibleProducts.length, 1);
      expect(cubit.state.visibleProducts.first.id, 'p2');
    });

    test('filters by search text', () async {
      final CatalogCubit cubit = CatalogCubit(_FakeCatalogRepository());
      await cubit.loadCatalog();
      cubit.search('ear');

      expect(cubit.state.visibleProducts.length, 1);
      expect(cubit.state.visibleProducts.first.id, 'p1');
    });
  });
}
