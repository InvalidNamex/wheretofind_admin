import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wheretofind/data/repositories/district_repository.dart';
import 'package:wheretofind/features/home/bloc/district_state.dart';

class DistrictCubit extends Cubit<DistrictState> {
  final DistrictRepository repository;

  DistrictCubit({required this.repository}) : super(DistrictInitial());

  Future<void> load() async {
    emit(DistrictLoading());
    try {
      final districts = await repository.fetchAll();
      emit(DistrictLoaded(districts));
    } catch (e) {
      emit(DistrictError(e.toString()));
    }
  }
}
