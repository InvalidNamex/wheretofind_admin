import 'package:equatable/equatable.dart';
import 'package:wheretofind/data/models/district.dart';

abstract class DistrictState extends Equatable {
  const DistrictState();

  @override
  List<Object?> get props => [];
}

class DistrictInitial extends DistrictState {}

class DistrictLoading extends DistrictState {}

class DistrictLoaded extends DistrictState {
  final List<District> districts;

  const DistrictLoaded(this.districts);

  @override
  List<Object?> get props => [districts];
}

class DistrictError extends DistrictState {
  final String message;

  const DistrictError(this.message);

  @override
  List<Object?> get props => [message];
}
