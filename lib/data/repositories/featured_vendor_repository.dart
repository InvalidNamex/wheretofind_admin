import 'package:wheretofind/core/services/supabase_service.dart';
import 'package:wheretofind/data/models/vendor.dart';

class FeaturedVendorRepository {
  static const _select =
      '*, vendor_sub_category(id, sub_category_id, sub_category(*))';

  Future<List<Vendor>> fetchAll({
    int? categoryId,
    int? subCategoryId,
  }) async {
    var query = supabase
        .from('vendors')
        .select(_select)
        .eq('is_featured', true);

    if (categoryId != null) {
      query = query.eq('category_id', categoryId);
    }

    final response = await query.order('priority', ascending: true);
    List<Vendor> vendors = (response as List)
        .map((json) => Vendor.fromJson(json as Map<String, dynamic>))
        .toList();

    if (subCategoryId != null) {
      vendors = vendors
          .where(
            (v) => v.subCategories.any((sc) => sc.id == subCategoryId),
          )
          .toList();
    }

    return vendors;
  }

  Future<Vendor> setFeatured(int vendorId, Map<String, dynamic> data) async {
    final payload = {
      'is_featured': true,
      ...data,
    };
    final response = await supabase
        .from('vendors')
        .update(payload)
        .eq('id', vendorId)
        .select(_select)
        .single();
    return Vendor.fromJson(response);
  }

  Future<Vendor> update(int vendorId, Map<String, dynamic> data) async {
    final response = await supabase
        .from('vendors')
        .update(data)
        .eq('id', vendorId)
        .select(_select)
        .single();
    return Vendor.fromJson(response);
  }

  Future<void> removeFeatured(int vendorId) async {
    await supabase.from('vendors').update({
      'is_featured': false,
      'priority': null,
      'start_date': null,
      'end_date': null,
    }).eq('id', vendorId);
  }
}
