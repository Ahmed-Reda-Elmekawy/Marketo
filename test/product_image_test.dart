import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:marketo/features/catalog/domain/entities/product.dart';
import 'package:marketo/features/catalog/presentation/widgets/product_image.dart';

Product _product({String imageUrl = '', String imageAsset = ''}) {
  return Product(
    id: 'p1',
    categoryId: 'electronics',
    nameEn: 'Test product',
    nameAr: 'منتج تجربة',
    descriptionEn: 'Test description',
    descriptionAr: 'وصف تجربة',
    price: 100,
    imageUrl: imageUrl,
    imageAsset: imageAsset,
  );
}

Widget _wrap(Product product) {
  return MaterialApp(
    home: Scaffold(
      body: SizedBox(
        width: 200,
        height: 200,
        child: ProductImage(product: product),
      ),
    ),
  );
}

void main() {
  testWidgets('shows the placeholder when a product has no image', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_wrap(_product()));

    final Finder placeholder = find.byKey(ProductImage.placeholderKey);
    expect(placeholder, findsOneWidget);
    expect(
      (tester.widget<Image>(placeholder).image as AssetImage).assetName,
      ProductImage.placeholderAsset,
    );
  });

  testWidgets('shows the placeholder for a video-only image url', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(_product(imageUrl: 'https://media.test/clip.mp4?token=abc')),
    );

    expect(find.byKey(ProductImage.placeholderKey), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('shows the placeholder for a blank image url', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_wrap(_product(imageUrl: '   ')));

    expect(find.byKey(ProductImage.placeholderKey), findsOneWidget);
  });
}
