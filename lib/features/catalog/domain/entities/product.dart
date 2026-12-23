/// A sellable product.
///
/// The entity is deliberately transport-free: the same object is produced by
/// the bundled demo data and, later, by the Odoo data source.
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
    this.emoji = '',
    this.imageAsset = '',
    this.imageUrl = '',
    this.rating = 4.5,
    this.unitEn = '',
    this.unitAr = '',
  });

  final String id;
  final String categoryId;
  final String nameEn;
  final String nameAr;
  final String descriptionEn;
  final String descriptionAr;
  final double price;
  final double? oldPrice;
  final String emoji;
  final String imageAsset;
  final String imageUrl;
  final double rating;
  final String unitEn;
  final String unitAr;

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

  bool get hasDiscount => oldPrice != null && oldPrice! > price;
}
