import 'package:equatable/equatable.dart';
import 'package:wheretofind/data/models/vendor.dart';
import 'package:wheretofind/data/models/vendor_image.dart';

abstract class VendorDetailState extends Equatable {
  const VendorDetailState();

  @override
  List<Object?> get props => [];
}

class VendorDetailInitial extends VendorDetailState {}

class VendorDetailLoading extends VendorDetailState {}

class VendorDetailLoaded extends VendorDetailState {
  final Vendor vendor;
  final List<VendorImage> images;
  final int visitCount;

  const VendorDetailLoaded({
    required this.vendor,
    required this.images,
    required this.visitCount,
  });

  @override
  List<Object?> get props => [vendor, images, visitCount];
}

class VendorDetailError extends VendorDetailState {
  final String message;

  const VendorDetailError(this.message);

  @override
  List<Object?> get props => [message];
}
