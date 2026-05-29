import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wheretofind/core/services/storage_service.dart';
import 'package:wheretofind/data/repositories/promotion_repository.dart';
import 'package:wheretofind/features/promotions/bloc/promotion_state.dart';

class PromotionCubit extends Cubit<PromotionState> {
  final PromotionRepository repository;
  final _storageService = StorageService();

  PromotionCubit({required this.repository}) : super(PromotionInitial());

  Future<void> load() async {
    emit(PromotionLoading());
    try {
      final promotions = await repository.fetchAll();
      emit(PromotionLoaded(promotions));
    } catch (e) {
      emit(PromotionError(e.toString()));
    }
  }

  Future<void> add(Map<String, dynamic> data) async {
    try {
      await repository.insert(data);
      await load();
    } catch (e) {
      emit(PromotionError(e.toString()));
    }
  }

  Future<void> update(int id, Map<String, dynamic> data) async {
    try {
      await repository.update(id, data);
      await load();
    } catch (e) {
      emit(PromotionError(e.toString()));
    }
  }

  Future<void> delete(int id, {String? imageUrl}) async {
    try {
      if (imageUrl != null) {
        final path = _storageService.extractPathFromUrl(imageUrl, 'banners');
        if (path != null) {
          await _storageService.deleteImage(bucket: 'banners', path: path);
        }
      }
      await repository.delete(id);
      await load();
    } catch (e) {
      emit(PromotionError(e.toString()));
    }
  }
}
