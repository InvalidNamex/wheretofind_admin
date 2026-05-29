import 'dart:ui';

import 'package:equatable/equatable.dart';

class SubCategory extends Equatable {
  final int id;
  final String subCategoryName;
  final String? subCategoryEn;
  final int categoryId;
  final String? subCategoryImage;

  const SubCategory({
    required this.id,
    required this.subCategoryName,
    this.subCategoryEn,
    required this.categoryId,
    this.subCategoryImage,
  });

  factory SubCategory.fromJson(Map<String, dynamic> json) {
    return SubCategory(
      id: json['id'] as int,
      subCategoryName: json['sub_category_name'] as String,
      subCategoryEn: json['sub_category_en'] as String?,
      categoryId: json['category_id'] as int,
      subCategoryImage: json['sub_category_image'] as String?,
    );
  }

  String localizedName(Locale locale) {
    if (locale.languageCode == 'en') {
      return subCategoryEn ?? subCategoryName;
    }
    return subCategoryName;
  }

  @override
  List<Object?> get props => [
    id,
    subCategoryName,
    subCategoryEn,
    categoryId,
    subCategoryImage,
  ];
}
