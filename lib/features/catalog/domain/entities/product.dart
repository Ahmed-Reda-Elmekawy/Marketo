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
    this.comparePrice,
    this.oldPrice,
    this.cost,
    this.sku = '',
    this.emoji = '',
    this.imageAsset = '',
    this.imageUrl = '',
    this.rating,
    this.reviews,
    this.unitEn = '',
    this.unitAr = '',
    this.colors = const <String>[],
    this.attributes = const <String>[],
    this.bulletsEn = const <String>[],
    this.bulletsAr = const <String>[],
    this.descriptionLongEn = '',
    this.descriptionLongAr = '',
    this.images = const <String>[],
    this.sizes = const <String>[],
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

  /// Odoo compare-at price (what the product costs before the store offer).
  final double? comparePrice;

  /// Catalogue cost before the pricing rule, when known.
  final double? cost;
  final String sku;
  final String emoji;
  final String imageAsset;
  final String imageUrl;
  final double? rating;
  final int? reviews;
  final String unitEn;
  final String unitAr;
  final List<String> colors;
  final List<String> attributes;
  final List<String> bulletsEn;
  final List<String> bulletsAr;

  /// Full description from Odoo, shown under the short one when present.
  final String descriptionLongEn;
  final String descriptionLongAr;

  /// Every picture Odoo has for the product, in display order.
  final List<String> images;

  /// Size options (S, M, L, 42...) when the product has them.
  final List<String> sizes;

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

  String longDescription(String languageCode) {
    final String value =
        languageCode == 'ar' ? descriptionLongAr : descriptionLongEn;
    if (value.trim().isNotEmpty) {
      return value;
    }
    return languageCode == 'ar' ? descriptionLongEn : descriptionLongAr;
  }

  /// Gallery pictures: every API image, or the single list image.
  List<String> get galleryImages {
    if (images.isNotEmpty) {
      return images;
    }
    final String single = imageUrl.trim();
    return single.isEmpty ? const <String>[] : <String>[single];
  }

  List<String> bullets(String languageCode) =>
      languageCode == 'ar' ? bulletsAr : bulletsEn;

  bool get hasDiscount => oldPrice != null && oldPrice! > price;

  /// Serialised for the saved cart on this device.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'categoryId': categoryId,
        'nameEn': nameEn,
        'nameAr': nameAr,
        'descriptionEn': descriptionEn,
        'descriptionAr': descriptionAr,
        'price': price,
        'comparePrice': comparePrice,
        'imageUrl': imageUrl,
        'sku': sku,
        'images': images,
        'rating': rating,
        'reviews': reviews,
      };

  static Product fromJson(Map<String, dynamic> json) {
    double asMoney(Object? value) => value is num ? value.toDouble() : 0;
    double? asOptionalMoney(Object? value) =>
        value is num ? value.toDouble() : null;
    final Object? rawImages = json['images'];
    return Product(
      id: '${json['id'] ?? ''}',
      categoryId: '${json['categoryId'] ?? ''}',
      nameEn: '${json['nameEn'] ?? ''}',
      nameAr: '${json['nameAr'] ?? ''}',
      descriptionEn: '${json['descriptionEn'] ?? ''}',
      descriptionAr: '${json['descriptionAr'] ?? ''}',
      price: asMoney(json['price']),
      comparePrice: asOptionalMoney(json['comparePrice']),
      imageUrl: '${json['imageUrl'] ?? ''}',
      sku: '${json['sku'] ?? ''}',
      images: rawImages is List
          ? rawImages.map((Object? value) => '$value').toList(growable: false)
          : const <String>[],
      rating: asOptionalMoney(json['rating']),
      reviews: json['reviews'] is int ? json['reviews'] as int : null,
    );
  }

  bool get hasVariants =>
      colors.isNotEmpty || attributes.isNotEmpty || bulletsEn.isNotEmpty;
}
