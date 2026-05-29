import 'package:equatable/equatable.dart';

class VendorViewStat extends Equatable {
  final int vendorId;
  final String vendorName;
  final String? vendorNameEn;
  final int viewCount;

  const VendorViewStat({
    required this.vendorId,
    required this.vendorName,
    this.vendorNameEn,
    required this.viewCount,
  });

  @override
  List<Object?> get props => [vendorId, vendorName, vendorNameEn, viewCount];
}
