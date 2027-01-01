import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:marketo/features/catalog/data/product_payload.dart';
import 'package:marketo/features/catalog/domain/entities/product.dart';

Product _product({
  List<String> imageUrls = const <String>[],
  List<ProductVariantGroup> variantGroups = const <ProductVariantGroup>[],
}) {
  return Product(
    id: '1',
    categoryId: 'c',
    nameEn: 'Watch',
    nameAr: 'Watch',
    descriptionEn: '',
    descriptionAr: '',
    price: 100,
    imageUrl: 'https://example.com/main.jpg',
    imageUrls: imageUrls,
    variantGroups: variantGroups,
  );
}

void main() {
  group('gallery images', () {
    test('main image first, extras after, duplicates and blanks removed',
        () {
      final Product product = _product(
        imageUrls: <String>[
          'https://example.com/a.jpg',
          'https://example.com/main.jpg',
          '  ',
          'https://example.com/b.jpg',
        ],
      );
      expect(product.galleryImages, <String>[
        'https://example.com/main.jpg',
        'https://example.com/a.jpg',
        'https://example.com/b.jpg',
      ]);
    });

    test('payload parser reads image lists of strings and maps', () {
      expect(
        parseImageUrls(<String, dynamic>{
          'image_urls': <Object?>[
            'https://example.com/a.jpg',
            <String, String>{'url': 'https://example.com/b.jpg'},
            '',
          ],
        }),
        <String>[
          'https://example.com/a.jpg',
          'https://example.com/b.jpg',
        ],
      );
      expect(parseImageUrls(<String, dynamic>{}), isEmpty);
    });
  });

  group('variants', () {
    test('payload parser reads bilingual variant groups', () {
      final List<ProductVariantGroup> groups =
          parseVariantGroups(<String, dynamic>{
        'variants': <Object?>[
          <String, Object?>{
            'name_en': 'Size',
            'name_ar': 'Size AR',
            'values': <Object?>['S', 'M', 'L'],
          },
          <String, Object?>{'name': 'Empty', 'values': <Object?>[]},
        ],
      });
      expect(groups, hasLength(1));
      expect(groups.single.name('en'), 'Size');
      expect(groups.single.values('en'), <String>['S', 'M', 'L']);
    });

    test('no variant data means no selector groups', () {
      expect(_product().effectiveVariantGroups, isEmpty);
      expect(_product().hasVariants, isFalse);
    });

    test('cart keeps different variants of one product apart', () {
      final CartCubit cart = CartCubit();
      final Product product = _product();
      cart.add(product, variantLabel: 'Size: M');
      cart.add(product, variantLabel: 'Size: L');
      cart.add(product, variantLabel: 'Size: M');
      expect(cart.state.items, hasLength(2));
      expect(cart.state.items.first.quantity, 2);
      expect(cart.state.items.first.variantLabel, 'Size: M');
    });
  });
}
