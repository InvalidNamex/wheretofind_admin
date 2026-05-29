import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wheretofind/core/services/storage_service.dart';
import 'package:wheretofind/data/repositories/category_repository.dart';
import 'package:wheretofind/features/home/bloc/category_state.dart';

class CategoryCubit extends Cubit<CategoryState> {
  final CategoryRepository repository;

  CategoryCubit({required this.repository}) : super(CategoryInitial());

  final _storageService = StorageService();

  Future<void> load() async {
    emit(CategoryLoading());
    try {
      final categories = await repository.fetchAll();
      emit(CategoryLoaded(categories));
    } catch (e) {
      emit(CategoryError(e.toString()));
    }
  }

  Future<void> addCategory({
    required String categoryName,
    String? categoryNameEn,
    String? categoryImage,
  }) async {
    try {
      await repository.insert(
        categoryName: categoryName,
        categoryNameEn: categoryNameEn,
        categoryImage: categoryImage,
      );
      await load();
    } catch (e) {
      emit(CategoryError(e.toString()));
    }
  }

  Future<void> updateCategory({
    required int id,
    required String categoryName,
    String? categoryNameEn,
    String? categoryImage,
    String? oldImageUrl,
  }) async {
    try {
      if (oldImageUrl != null) {
        final path = _storageService.extractPathFromUrl(
          oldImageUrl,
          'categories',
        );
        if (path != null) {
          await _storageService.deleteImage(bucket: 'categories', path: path);
        }
      }
      await repository.update(
        id: id,
        categoryName: categoryName,
        categoryNameEn: categoryNameEn,
        categoryImage: categoryImage,
      );
      await load();
    } catch (e) {
      emit(CategoryError(e.toString()));
    }
  }

  Future<void> deleteCategory(int id, {String? imageUrl}) async {
    try {
      if (imageUrl != null) {
        final path = _storageService.extractPathFromUrl(imageUrl, 'categories');
        if (path != null) {
          await _storageService.deleteImage(bucket: 'categories', path: path);
        }
      }
      await repository.delete(id);
      await load();
    } catch (e) {
      emit(CategoryError(e.toString()));
    }
  }
}
