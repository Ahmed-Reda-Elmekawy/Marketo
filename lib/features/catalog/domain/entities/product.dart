/// A sellable product.
///
/// The entity is transport-free: the same object is produced by the bundled
/// catalogue and, later, by the Odoo data source.
class Product {
  const Product({
    required this.id,
    required this.categoryId,
    required this.nameEn,
    required this.nameAr,
    required this.descriptionEn,
    required this.descriptionAr,
    required this.price,
    this.oldPrice,
    this.cost,
    this.sku = '',
    this.emoji = '',
    this.imageAsset = '',
    this.imageUrl = '',
    this.rating = 4.5,
    this.reviews = 0,
    this.unitEn = '',
    this.unitAr = '',
    this.colors = const <String>[],
    this.attributes = const <String>[],
    this.imageUrls = const <String>[],
    this.variantGroups = const <ProductVariantGroup>[],
    this.bulletsEn = const <String>[],
    this.bulletsAr = const <String>[],
  });

  final String id;
  final String categoryId;
  final String nameEn;
  final String nameAr;
  final String descriptionEn;
  final String descriptionAr;

  /// Selling price after the 10% offer.
  final double price;

  /// Struck price shown beside [price].
  final double? oldPrice;

  /// Catalogue cost before the pricing rule, when known.
  final double? cost;
  final String sku;
  final String emoji;
  final String imageAsset;
  final String imageUrl;
  final double rating;
  final int reviews;
  final String unitEn;
  final String unitAr;
  final List<String> colors;
  final List<String> attributes;

  /// Every gallery image after the main [imageUrl], in display order.
  final List<String> imageUrls;

  /// Variant groups (size, colour, ...) when the product really has them.
  final List<ProductVariantGroup> variantGroups;
  final List<String> bulletsEn;
  final List<String> bulletsAr;

  String name(String languageCode) {
    final String value = languageCode == 'ar' ? nameAr : nameEn;
    if (value.trim().isNotEmpty) {
      return value;
    }
    return languageCode == 'ar' ? nameEn : nameAr;
  }

  String description(String languageCode) {
    final String value =
        languageCode == 'ar' ? descriptionAr : descriptionEn;
    if (value.trim().isNotEmpty) {
      return value;
    }
    return languageCode == 'ar' ? descriptionEn : descriptionAr;
  }

  String unit(String languageCode) => languageCode == 'ar' ? unitAr : unitEn;

  List<String> bullets(String languageCode) =>
      languageCode == 'ar' ? bulletsAr : bulletsEn;

  bool get hasDiscount => oldPrice != null && oldPrice! > price;

  bool get hasVariants =>
      variantGroups.isNotEmpty ||
      colors.isNotEmpty ||
      attributes.isNotEmpty;

  /// All gallery images: the main image first, then [imageUrls],
  /// de-duplicated and without blanks.
  List<String> get galleryImages {
    final List<String> images = <String>[];
    for (final String url in <String>[imageUrl, ...imageUrls]) {
      final String trimmed = url.trim();
      if (trimmed.isNotEmpty && !images.contains(trimmed)) {
        images.add(trimmed);
      }
    }
    return images;
  }

  /// Variant groups to offer, including the legacy colour/attribute lists
  /// as their own groups when no structured groups were supplied.
  List<ProductVariantGroup> get effectiveVariantGroups {
    if (variantGroups.isNotEmpty) {
      return variantGroups;
    }
    return <ProductVariantGroup>[
      if (colors.isNotEmpty)
        ProductVariantGroup(
          nameEn: 'Colour',
          nameAr: 'اللون',
          valuesEn: colors,
          valuesAr: colors,
        ),
      if (attributes.isNotEmpty)
        ProductVariantGroup(
          nameEn: 'Options',
          nameAr: 'الخيارات',
          valuesEn: attributes,
          valuesAr: attributes,
        ),
    ];
  }
}

/// One variant dimension of a product, such as size or colour, with the
/// values the customer can choose from.
class ProductVariantGroup {
  const ProductVariantGroup({
    required this.nameEn,
    required this.nameAr,
    required this.valuesEn,
    required this.valuesAr,
  });

  final String nameEn;
  final String nameAr;
  final List<String> valuesEn;
  final List<String> valuesAr;

  String name(String languageCode) {
    final String value = languageCode == 'ar' ? nameAr : nameEn;
    return value.trim().isNotEmpty
        ? value
        : (languageCode == 'ar' ? nameEn : nameAr);
  }

  List<String> values(String languageCode) {
    final List<String> value = languageCode == 'ar' ? valuesAr : valuesEn;
    return value.isNotEmpty
        ? value
        : (languageCode == 'ar' ? valuesEn : valuesAr);
  }
}
