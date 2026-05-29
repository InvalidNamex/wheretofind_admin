import 'package:equatable/equatable.dart';
import 'package:wheretofind/data/models/vendor.dart';

abstract class FeaturedVendorState extends Equatable {
  const FeaturedVendorState();

  @override
  List<Object?> get props => [];
}

class FeaturedVendorInitial extends FeaturedVendorState {}

class FeaturedVendorLoading extends FeaturedVendorState {}

class FeaturedVendorLoaded extends FeaturedVendorState {
  final List<Vendor> vendors;

  const FeaturedVendorLoaded(this.vendors);

  @override
  List<Object?> get props => [vendors];
}

class FeaturedVendorError extends FeaturedVendorState {
  final String message;

  const FeaturedVendorError(this.message);

  @override
  List<Object?> get props => [message];
}
