import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wheretofind/core/services/storage_service.dart';
import 'package:wheretofind/data/repositories/image_repository.dart';
import 'package:wheretofind/data/repositories/vendor_repository.dart';
import 'package:wheretofind/features/home/bloc/vendor_state.dart';

class VendorCubit extends Cubit<VendorState> {
  final VendorRepository repository;
  final ImageRepository imageRepository;
  final _storageService = StorageService();

  VendorCubit({required this.repository, required this.imageRepository})
    : super(VendorInitial());

  Future<void> load({String? searchQuery}) async {
    emit(VendorLoading());
    try {
      final vendors = await repository.fetchVendors(searchQuery: searchQuery);
      emit(VendorLoaded(vendors));
    } catch (e) {
      emit(VendorError(e.toString()));
    }
  }

  Future<void> addVendor(Map<String, dynamic> data) async {
    try {
      await repository.insert(data);
      await load();
    } catch (e) {
      emit(VendorError(e.toString()));
    }
  }

  Future<void> updateVendor(int id, Map<String, dynamic> data) async {
    try {
      await repository.update(id, data);
      await load();
    } catch (e) {
      emit(VendorError(e.toString()));
    }
  }

  Future<void> deleteVendor(int id, {String? profilePhotoUrl}) async {
    try {
      // Remove profile photo from bucket
      if (profilePhotoUrl != null) {
        final path = _storageService.extractPathFromUrl(
          profilePhotoUrl,
          'profile',
        );
        if (path != null) {
          await _storageService.deleteImage(bucket: 'profile', path: path);
        }
      }
      // Remove gallery images from bucket before deleting DB rows
      final images = await imageRepository.fetchImages(id);
      for (final img in images) {
        if (img.image != null) {
          final path = _storageService.extractPathFromUrl(img.image!, 'images');
          if (path != null) {
            await _storageService.deleteImage(bucket: 'images', path: path);
          }
        }
      }
      await repository.delete(id);
      await load();
    } catch (e) {
      emit(VendorError(e.toString()));
    }
  }

  Future<void> addVendorWithImages(
    Map<String, dynamic> data,
    List<String> imageUrls,
    List<int> subCategoryIds,
  ) async {
    try {
      final vendor = await repository.insert(data);
      await repository.setSubCategories(vendor.id, subCategoryIds);
      for (final url in imageUrls) {
        await imageRepository.insert(imageUrl: url, vendorId: vendor.id);
      }
      await load();
    } catch (e) {
      emit(VendorError(e.toString()));
      rethrow;
    }
  }

  Future<void> updateVendorWithImages(
    int id,
    Map<String, dynamic> data,
    List<String> newImageUrls,
    List<int> deletedImageIds,
    List<String> deletedImageUrls,
    List<int> subCategoryIds, {
    String? oldProfilePhotoUrl,
  }) async {
    try {
      // Delete old profile photo from bucket if it was replaced
      if (oldProfilePhotoUrl != null) {
        final path = _storageService.extractPathFromUrl(
          oldProfilePhotoUrl,
          'profile',
        );
        if (path != null) {
          await _storageService.deleteImage(bucket: 'profile', path: path);
        }
      }
      await repository.update(id, data);
      await repository.setSubCategories(id, subCategoryIds);
      // Delete bucket files for removed images
      for (final url in deletedImageUrls) {
        final path = _storageService.extractPathFromUrl(url, 'images');
        if (path != null) {
          await _storageService.deleteImage(bucket: 'images', path: path);
        }
      }
      for (final imgId in deletedImageIds) {
        await imageRepository.delete(imgId);
      }
      for (final url in newImageUrls) {
        await imageRepository.insert(imageUrl: url, vendorId: id);
      }
      await load();
    } catch (e) {
      emit(VendorError(e.toString()));
      rethrow;
    }
  }
}
