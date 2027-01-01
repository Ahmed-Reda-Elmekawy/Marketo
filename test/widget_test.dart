import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show IconData, Icons;
import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/app/app.dart';
import 'package:marketo/core/data/local_store.dart';
import 'package:marketo/features/catalog/domain/entities/category.dart';
import 'package:marketo/features/catalog/domain/entities/product.dart';
import 'package:marketo/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:marketo/features/catalog/presentation/widgets/product_card.dart';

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

void main() {
  testWidgets('home tab shows the catalog grid', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await LocalStore.instance.setBool(StoreKeys.onboardingSeen, true);
    await tester.pumpWidget(
      MarketoApp(catalogRepository: _FakeCatalogRepository()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2100));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(ProductCard), findsOneWidget);
    expect(find.text('سماعات بلوتوث برو'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('التوصيل إلى'), findsNothing);
    expect(find.text('اختر عنوانًا'), findsNothing);

    // Five bottom tabs, Favourites included.
    final SemanticsHandle semantics = tester.ensureSemantics();
    for (final String label in <String>[
      'الرئيسية',
      'الأقسام',
      'المفضلة',
      'السلة',
      'حسابي',
    ]) {
      expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
    }

    // The header carries notifications only: no cart or favourites
    // icon sits in the header band. Those icons belong to the bottom
    // bar (and the product-card heart) further down the screen.
    expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);
    for (final IconData icon in <IconData>[
      Icons.shopping_cart_outlined,
      Icons.favorite_border_rounded,
      Icons.favorite_border,
    ]) {
      for (final Element element in find.byIcon(icon).evaluate()) {
        final double top = tester.getTopLeft(find.byWidget(element.widget)).dy;
        expect(top, greaterThan(120), reason: '$icon in the header');
      }
    }

    // The brand lockup stays on the left even in Arabic RTL, with
    // the header actions on the right.
    final Finder logo = find.byWidgetPredicate(
      (Widget widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName ==
              'assets/branding/phone_mark.png',
    );
    expect(logo, findsOneWidget);
    final double logoLeft = tester.getTopLeft(logo).dx;
    final double notificationsLeft = tester
        .getTopLeft(find.byIcon(Icons.notifications_none_rounded))
        .dx;
    expect(logoLeft, lessThan(60));
    expect(notificationsLeft, greaterThan(logoLeft + 200));
    semantics.dispose();
  });
}
