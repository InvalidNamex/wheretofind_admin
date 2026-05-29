import 'package:equatable/equatable.dart';

class Promotion extends Equatable {
  final int id;
  final String imageUrl;
  final int vendorId;
  final String? vendorName;
  final String? vendorNameEn;
  final bool isActive;
  final DateTime startDate;
  final DateTime endDate;

  const Promotion({
    required this.id,
    required this.imageUrl,
    required this.vendorId,
    this.vendorName,
    this.vendorNameEn,
    required this.isActive,
    required this.startDate,
    required this.endDate,
  });

  factory Promotion.fromJson(Map<String, dynamic> json) {
    final vendorsMap = json['vendors'] as Map<String, dynamic>?;
    return Promotion(
      id: json['id'] as int,
      imageUrl: json['image_url'] as String,
      vendorId: json['vendor_id'] as int,
      vendorName: vendorsMap?['business_name'] as String?,
      vendorNameEn: vendorsMap?['business_name_en'] as String?,
      isActive: json['is_active'] as bool,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
    );
  }

  Promotion copyWith({
    int? id,
    String? imageUrl,
    int? vendorId,
    String? vendorName,
    String? vendorNameEn,
    bool? isActive,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return Promotion(
      id: id ?? this.id,
      imageUrl: imageUrl ?? this.imageUrl,
      vendorId: vendorId ?? this.vendorId,
      vendorName: vendorName ?? this.vendorName,
      vendorNameEn: vendorNameEn ?? this.vendorNameEn,
      isActive: isActive ?? this.isActive,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }

  @override
  List<Object?> get props => [id, imageUrl, vendorId, isActive, startDate, endDate];
}
