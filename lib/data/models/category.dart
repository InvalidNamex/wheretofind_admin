import 'dart:ui';

import 'package:equatable/equatable.dart';

class Category extends Equatable {
  final int id;
  final String categoryName;
  final String? categoryNameEn;
  final String? categoryImage;

  const Category({
    required this.id,
    required this.categoryName,
    this.categoryNameEn,
    this.categoryImage,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int,
      categoryName: json['category_name'] as String,
      categoryNameEn: json['category_name_en'] as String?,
      categoryImage: json['category_image'] as String?,
    );
  }

  String localizedName(Locale locale) {
    if (locale.languageCode == 'en') {
      return categoryNameEn ?? categoryName;
    }
    return categoryName;
  }

  @override
  List<Object?> get props => [id, categoryName, categoryNameEn, categoryImage];
}
