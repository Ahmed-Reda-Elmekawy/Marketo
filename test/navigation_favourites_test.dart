import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/app/app.dart';
import 'package:marketo/core/data/local_store.dart';
import 'package:marketo/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:marketo/features/catalog/domain/entities/category.dart';
import 'package:marketo/features/catalog/domain/entities/product.dart';
import 'package:marketo/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:marketo/features/catalog/presentation/cubit/catalog_cubit.dart';
import 'package:marketo/features/favourites/presentation/cubit/favourites_cubit.dart';
import 'package:marketo/features/favourites/presentation/pages/favourites_page.dart';
import 'package:marketo/features/product/presentation/pages/product_page.dart';
import 'package:marketo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class _FakeCatalogRepository implements CatalogRepository {
  @override
  Future<List<Category>> getCategories() async => const <Category>[
    Category(id: 'electronics', nameEn: 'Electronics', nameAr: 'إلكترونيات'),
  ];

  @override
  Future<Product?> getProductById(String id) async => null;

  @override
  Future<List<Product>> getProducts({String? categoryId}) async =>
      const <Product>[
        Product(
          id: 'p1',
          categoryId: 'electronics',
          nameEn: 'Wireless Earbuds Pro',
          nameAr: 'سماعات بلوتوث برو',
          descriptionEn: 'Demo product',
          descriptionAr: 'منتج تجريبي',
          price: 1299,
        ),
      ];
}

Future<FavouritesCubit> _pumpProductPage(
  WidgetTester tester, {
  required String languageCode,
}) async {
  await LocalStore.instance.setJson(StoreKeys.favourites, <String>[]);
  final FavouritesCubit favourites = FavouritesCubit();
  addTearDown(favourites.close);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<CatalogCubit>(
          create: (_) =>
              CatalogCubit(_FakeCatalogRepository())..loadCatalog(),
        ),
        BlocProvider<CartCubit>(create: (_) => CartCubit()),
        BlocProvider<FavouritesCubit>.value(value: favourites),
      ],
      child: MaterialApp(
        locale: Locale(languageCode),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const ProductPage(productId: 'p1'),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  return favourites;
}

void main() {
  testWidgets('bottom bar has five tabs and Favourites opens from it', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    final SemanticsHandle semantics = tester.ensureSemantics();

    await LocalStore.instance.setBool(StoreKeys.onboardingSeen, true);
    await LocalStore.instance.setJson(StoreKeys.favourites, <String>[]);
    await tester.pumpWidget(
      MarketoApp(catalogRepository: _FakeCatalogRepository()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2100));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    for (final String label in <String>[
      'الرئيسية',
      'الأقسام',
      'المفضلة',
      'السلة',
      'حسابي',
    ]) {
      expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
    }

    await tester.tap(find.bySemanticsLabel('المفضلة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(FavouritesPage), findsOneWidget);
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    // The bottom bar stays visible on the Favourites tab.
    expect(find.bySemanticsLabel('الرئيسية'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('product heart adds to and removes from favourites (Arabic)', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    final SemanticsHandle semantics = tester.ensureSemantics();

    final FavouritesCubit favourites = await _pumpProductPage(
      tester,
      languageCode: 'ar',
    );

    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
    expect(find.bySemanticsLabel('أضف إلى المفضلة'), findsOneWidget);
    expect(favourites.state, isEmpty);

    await tester.tap(find.bySemanticsLabel('أضف إلى المفضلة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(favourites.state, <String>['p1']);
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    expect(find.bySemanticsLabel('أزِل من المفضلة'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('أزِل من المفضلة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(favourites.state, isEmpty);
    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
    expect(find.bySemanticsLabel('أضف إلى المفضلة'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('product heart carries English screen-reader labels', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    final SemanticsHandle semantics = tester.ensureSemantics();

    final FavouritesCubit favourites = await _pumpProductPage(
      tester,
      languageCode: 'en',
    );

    expect(find.bySemanticsLabel('Add to favourites'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Add to favourites'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(favourites.state, <String>['p1']);
    expect(find.bySemanticsLabel('Remove from favourites'), findsOneWidget);
    semantics.dispose();
  });
}
