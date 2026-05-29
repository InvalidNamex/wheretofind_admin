import 'package:equatable/equatable.dart';

class VendorImage extends Equatable {
  final int id;
  final int? vendorId;
  final String? image;

  const VendorImage({required this.id, this.vendorId, this.image});

  factory VendorImage.fromJson(Map<String, dynamic> json) {
    return VendorImage(
      id: json['id'] as int,
      vendorId: json['vendor'] as int?,
      image: json['image'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, vendorId, image];
}
