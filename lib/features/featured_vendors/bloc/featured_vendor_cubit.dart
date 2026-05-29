import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wheretofind/data/repositories/featured_vendor_repository.dart';
import 'package:wheretofind/features/featured_vendors/bloc/featured_vendor_state.dart';

class FeaturedVendorCubit extends Cubit<FeaturedVendorState> {
  final FeaturedVendorRepository repository;

  int? _categoryId;
  int? _subCategoryId;

  FeaturedVendorCubit({required this.repository})
      : super(FeaturedVendorInitial());

  Future<void> load({int? categoryId, int? subCategoryId}) async {
    _categoryId = categoryId;
    _subCategoryId = subCategoryId;
    emit(FeaturedVendorLoading());
    try {
      final vendors = await repository.fetchAll(
        categoryId: categoryId,
        subCategoryId: subCategoryId,
      );
      emit(FeaturedVendorLoaded(vendors));
    } catch (e) {
      emit(FeaturedVendorError(e.toString()));
    }
  }

  Future<void> reload() => load(
        categoryId: _categoryId,
        subCategoryId: _subCategoryId,
      );

  Future<void> addFeatured(int vendorId, Map<String, dynamic> data) async {
    try {
      await repository.setFeatured(vendorId, data);
      await reload();
    } catch (e) {
      emit(FeaturedVendorError(e.toString()));
    }
  }

  Future<void> update(int vendorId, Map<String, dynamic> data) async {
    try {
      await repository.update(vendorId, data);
      await reload();
    } catch (e) {
      emit(FeaturedVendorError(e.toString()));
    }
  }

  Future<void> remove(int vendorId) async {
    try {
      await repository.removeFeatured(vendorId);
      await reload();
    } catch (e) {
      emit(FeaturedVendorError(e.toString()));
    }
  }
}
