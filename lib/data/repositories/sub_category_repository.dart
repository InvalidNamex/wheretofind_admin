import 'package:wheretofind/core/services/supabase_service.dart';
import 'package:wheretofind/data/models/sub_category.dart';

class SubCategoryRepository {
  Future<List<SubCategory>> fetchAll() async {
    final response = await supabase
        .from('sub_category')
        .select()
        .order('id', ascending: true);
    return (response as List)
        .map((json) => SubCategory.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<SubCategory>> fetchByCategoryId(int categoryId) async {
    final response = await supabase
        .from('sub_category')
        .select()
        .eq('category_id', categoryId)
        .order('id', ascending: true);
    return (response as List)
        .map((json) => SubCategory.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<SubCategory> insert({
    required String subCategoryName,
    String? subCategoryEn,
    required int categoryId,
    String? subCategoryImage,
  }) async {
    final response = await supabase
        .from('sub_category')
        .insert({
          'sub_category_name': subCategoryName,
          'sub_category_en': subCategoryEn,
          'category_id': categoryId,
          'sub_category_image': subCategoryImage,
        })
        .select()
        .single();
    return SubCategory.fromJson(response);
  }

  Future<SubCategory> update({
    required int id,
    required String subCategoryName,
    String? subCategoryEn,
    required int categoryId,
    String? subCategoryImage,
  }) async {
    final response = await supabase
        .from('sub_category')
        .update({
          'sub_category_name': subCategoryName,
          'sub_category_en': subCategoryEn,
          'category_id': categoryId,
          'sub_category_image': subCategoryImage,
        })
        .eq('id', id)
        .select()
        .single();
    return SubCategory.fromJson(response);
  }

  Future<void> delete(int id) async {
    await supabase.from('sub_category').delete().eq('id', id);
  }
}
