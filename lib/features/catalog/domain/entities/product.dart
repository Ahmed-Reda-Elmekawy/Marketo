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
      colors.isNotEmpty || attributes.isNotEmpty || bulletsEn.isNotEmpty;
}
