import 'package:equatable/equatable.dart';

import '../../domain/entities/product.dart';

/// Wire shape of a product: `{id, name, price, image_url, category, sku}`.
class ProductModel extends Equatable {
  const ProductModel({
    required this.id,
    required this.name,
    required this.price,
    this.nameAr = '',
    this.nameEn = '',
    this.description = '',
    this.imageUrl = '',
    this.categoryId = '',
    this.sku = '',
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final String name = '${json['name'] ?? ''}'.trim();
    final Object? price = json['price'];
    final Object? category = json['category'];
    return ProductModel(
      id: '${json['id']}',
      name: name,
      price: price is num ? price.toDouble() : 0,
      nameAr: '${json['name_ar'] ?? ''}'.trim(),
      nameEn: '${json['name_en'] ?? ''}'.trim(),
      description: '${json['description'] ?? ''}'.trim(),
      imageUrl: '${json['image_url'] ?? ''}'.trim(),
      categoryId: category == null ? '' : '$category',
      sku: '${json['sku'] ?? ''}'.trim(),
    );
  }

  final String id;
  final String name;
  final double price;
  final String nameAr;
  final String nameEn;
  final String description;
  final String imageUrl;
  final String categoryId;
  final String sku;

  Product toEntity() => Product(
        id: id,
        categoryId: categoryId,
        nameEn: nameEn.isEmpty ? name : nameEn,
        nameAr: nameAr.isEmpty ? name : nameAr,
        descriptionEn: description,
        descriptionAr: description,
        price: price,
        imageUrl: imageUrl,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'price': price,
        'name_ar': nameAr,
        'name_en': nameEn,
        'description': description,
        'image_url': imageUrl,
        'category': categoryId,
        'sku': sku,
      };

  @override
  List<Object?> get props => <Object?>[
        id,
        name,
        price,
        nameAr,
        nameEn,
        description,
        imageUrl,
        categoryId,
        sku,
      ];
}
