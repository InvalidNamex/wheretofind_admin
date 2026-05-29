import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wheretofind/data/models/vendor.dart';
import 'package:wheretofind/data/repositories/image_repository.dart';
import 'package:wheretofind/data/repositories/log_repository.dart';
import 'package:wheretofind/data/repositories/vendor_repository.dart';
import 'package:wheretofind/features/vendor/bloc/vendor_detail_state.dart';

class VendorDetailCubit extends Cubit<VendorDetailState> {
  final ImageRepository imageRepository;
  final LogRepository logRepository;
  final VendorRepository vendorRepository;

  VendorDetailCubit({
    required this.imageRepository,
    required this.logRepository,
    required this.vendorRepository,
  }) : super(VendorDetailInitial());

  Future<void> loadVendorDetails(Vendor vendor) async {
    await loadVendorById(vendor.id);
  }

  Future<void> loadVendorById(int id) async {
    emit(VendorDetailLoading());
    try {
      final vendor = await vendorRepository.fetchVendorById(id);
      final images = await imageRepository.fetchImages(id);
      final visitCount = await logRepository.getVisitCount(id);
      emit(
        VendorDetailLoaded(
          vendor: vendor,
          images: images,
          visitCount: visitCount,
        ),
      );
    } catch (e) {
      emit(VendorDetailError(e.toString()));
    }
  }

  Future<void> toggleActive() async {
    final current = state;
    if (current is! VendorDetailLoaded) return;
    final newIsActive = !current.vendor.isActive;
    // Optimistic update so the UI reflects the change immediately.
    emit(
      VendorDetailLoaded(
        vendor: current.vendor.copyWith(isActive: newIsActive),
        images: current.images,
        visitCount: current.visitCount,
      ),
    );
    try {
      final updated = await vendorRepository.update(
        current.vendor.id,
        {'is_active': newIsActive},
      );
      emit(
        VendorDetailLoaded(
          vendor: updated,
          images: current.images,
          visitCount: current.visitCount,
        ),
      );
    } catch (_) {
      // Revert to the original state on failure.
      emit(
        VendorDetailLoaded(
          vendor: current.vendor,
          images: current.images,
          visitCount: current.visitCount,
        ),
      );
    }
  }
}
