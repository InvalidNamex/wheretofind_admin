import 'dart:ui';

import 'package:equatable/equatable.dart';

class District extends Equatable {
  final int id;
  final String districtName;
  final String? districtNameEn;

  const District({
    required this.id,
    required this.districtName,
    this.districtNameEn,
  });

  factory District.fromJson(Map<String, dynamic> json) {
    return District(
      id: json['id'] as int,
      districtName: json['district_name'] as String,
      districtNameEn: json['district_name_en'] as String?,
    );
  }

  String localizedName(Locale locale) {
    if (locale.languageCode == 'en') {
      return districtNameEn ?? districtName;
    }
    return districtName;
  }

  @override
  List<Object?> get props => [id, districtName, districtNameEn];
}
