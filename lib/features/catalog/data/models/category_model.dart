import 'package:equatable/equatable.dart';

import '../../domain/entities/category.dart';

/// Wire shape of a category: `{id, name}` or `{id, name_ar, name_en}`.
class CategoryModel extends Equatable {
  const CategoryModel({
    required this.id,
    required this.name,
    this.nameAr,
    this.nameEn,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final String name = '${json['name'] ?? ''}'.trim();
    return CategoryModel(
      id: '${json['id']}',
      name: name,
      nameAr: '${json['name_ar'] ?? name}'.trim(),
      nameEn: '${json['name_en'] ?? name}'.trim(),
    );
  }

  final String id;
  final String name;
  final String? nameAr;
  final String? nameEn;

  Category toEntity() => Category(
        id: id,
        nameAr: nameAr ?? name,
        nameEn: nameEn ?? name,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        if (nameAr != null) 'name_ar': nameAr,
        if (nameEn != null) 'name_en': nameEn,
      };

  @override
  List<Object?> get props => <Object?>[id, name, nameAr, nameEn];
}
