import 'package:wheretofind/core/services/supabase_service.dart';
import 'package:wheretofind/data/models/vendor_image.dart';

class ImageRepository {
  Future<List<VendorImage>> fetchImages(int vendorId) async {
    final response = await supabase
        .from('images')
        .select()
        .eq('vendor', vendorId)
        .order('created_at', ascending: false);
    return (response as List)
        .map((json) => VendorImage.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<VendorImage> insert({
    required String imageUrl,
    required int vendorId,
  }) async {
    final response = await supabase
        .from('images')
        .insert({'image': imageUrl, 'vendor': vendorId})
        .select()
        .single();
    return VendorImage.fromJson(response);
  }

  Future<void> delete(int id) async {
    await supabase.from('images').delete().eq('id', id);
  }

  Future<void> deleteByVendor(int vendorId) async {
    await supabase.from('images').delete().eq('vendor', vendorId);
  }
}
