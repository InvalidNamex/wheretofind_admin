import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wheretofind/core/services/storage_service.dart';
import 'package:wheretofind/data/repositories/sub_category_repository.dart';
import 'package:wheretofind/features/home/bloc/sub_category_state.dart';

class SubCategoryCubit extends Cubit<SubCategoryState> {
  final SubCategoryRepository repository;

  SubCategoryCubit({required this.repository}) : super(SubCategoryInitial());

  final _storageService = StorageService();

  Future<void> load() async {
    emit(SubCategoryLoading());
    try {
      final list = await repository.fetchAll();
      emit(SubCategoryLoaded(list));
    } catch (e) {
      emit(SubCategoryError(e.toString()));
    }
  }

  Future<void> loadByCategoryId(int categoryId) async {
    emit(SubCategoryLoading());
    try {
      final list = await repository.fetchByCategoryId(categoryId);
      emit(SubCategoryLoaded(list));
    } catch (e) {
      emit(SubCategoryError(e.toString()));
    }
  }

  Future<void> addSubCategory({
    required String subCategoryName,
    String? subCategoryEn,
    required int categoryId,
    String? subCategoryImage,
  }) async {
    try {
      await repository.insert(
        subCategoryName: subCategoryName,
        subCategoryEn: subCategoryEn,
        categoryId: categoryId,
        subCategoryImage: subCategoryImage,
      );
      await load();
    } catch (e) {
      emit(SubCategoryError(e.toString()));
    }
  }

  Future<void> updateSubCategory({
    required int id,
    required String subCategoryName,
    String? subCategoryEn,
    required int categoryId,
    String? subCategoryImage,
    String? oldImageUrl,
  }) async {
    try {
      if (oldImageUrl != null) {
        final path = _storageService.extractPathFromUrl(
          oldImageUrl,
          'sub_categories',
        );
        if (path != null) {
          await _storageService.deleteImage(
            bucket: 'sub_categories',
            path: path,
          );
        }
      }
      await repository.update(
        id: id,
        subCategoryName: subCategoryName,
        subCategoryEn: subCategoryEn,
        categoryId: categoryId,
        subCategoryImage: subCategoryImage,
      );
      await load();
    } catch (e) {
      emit(SubCategoryError(e.toString()));
    }
  }

  Future<void> deleteSubCategory(int id, {String? imageUrl}) async {
    try {
      if (imageUrl != null) {
        final path = _storageService.extractPathFromUrl(
          imageUrl,
          'sub_categories',
        );
        if (path != null) {
          await _storageService.deleteImage(
            bucket: 'sub_categories',
            path: path,
          );
        }
      }
      await repository.delete(id);
      await load();
    } catch (e) {
      emit(SubCategoryError(e.toString()));
    }
  }
}
