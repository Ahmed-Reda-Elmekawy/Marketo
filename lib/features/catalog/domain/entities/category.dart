/// A product category shown as a filter chip and a category tile.
class Category {
  const Category({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    this.productCount = 0,
  });

  final String id;
  final String nameEn;
  final String nameAr;
  final int productCount;

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  Category copyWith({int? productCount}) => Category(
        id: id,
        nameEn: nameEn,
        nameAr: nameAr,
        productCount: productCount ?? this.productCount,
      );
}
