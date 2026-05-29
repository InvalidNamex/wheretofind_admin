import 'package:wheretofind/core/services/supabase_service.dart';
import 'package:wheretofind/data/models/vendor.dart';

class VendorRepository {
  Future<List<Vendor>> fetchVendors({
    int? districtId,
    int? categoryId,
    String? searchQuery,
  }) async {
    var query = supabase
        .from('vendors')
        .select('*, vendor_sub_category(id, sub_category_id, sub_category(*))');

    if (districtId != null) {
      query = query.eq('district', districtId);
    }
    if (categoryId != null) {
      query = query.eq('category_id', categoryId);
    }
    if (searchQuery != null && searchQuery.isNotEmpty) {
      query = query.or(
        'business_name.ilike.%$searchQuery%,business_name_en.ilike.%$searchQuery%',
      );
    }

    final response = await query.order('business_name', ascending: true);
    return (response as List)
        .map((json) => Vendor.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<Vendor> fetchVendorById(int id) async {
    final response = await supabase
        .from('vendors')
        .select('*, vendor_sub_category(id, sub_category_id, sub_category(*))')
        .eq('id', id)
        .single();
    return Vendor.fromJson(response);
  }

  Future<Vendor> insert(Map<String, dynamic> data) async {
    final response = await supabase
        .from('vendors')
        .insert(data)
        .select('*, vendor_sub_category(id, sub_category_id, sub_category(*))')
        .single();
    return Vendor.fromJson(response);
  }

  Future<Vendor> update(int id, Map<String, dynamic> data) async {
    final response = await supabase
        .from('vendors')
        .update(data)
        .eq('id', id)
        .select('*, vendor_sub_category(id, sub_category_id, sub_category(*))')
        .single();
    return Vendor.fromJson(response);
  }

  Future<void> setSubCategories(int vendorId, List<int> subCategoryIds) async {
    await supabase
        .from('vendor_sub_category')
        .delete()
        .eq('vendor_id', vendorId);
    if (subCategoryIds.isNotEmpty) {
      await supabase
          .from('vendor_sub_category')
          .insert(
            subCategoryIds
                .map((id) => {'vendor_id': vendorId, 'sub_category_id': id})
                .toList(),
          );
    }
  }

  Future<void> delete(int id) async {
    // Delete related rows first, then the vendor
    await supabase.from('images').delete().eq('vendor', id);
    await supabase.from('log').delete().eq('vendor', id);
    await supabase.from('vendor_sub_category').delete().eq('vendor_id', id);
    await supabase.from('vendors').delete().eq('id', id);
  }
}
