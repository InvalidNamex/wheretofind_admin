import 'package:wheretofind/core/services/supabase_service.dart';
import 'package:wheretofind/data/models/category.dart';

class CategoryRepository {
  Future<List<Category>> fetchAll() async {
    final response = await supabase
        .from('categories')
        .select()
        .order('id', ascending: true);
    return (response as List)
        .map((json) => Category.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<Category> insert({
    required String categoryName,
    String? categoryNameEn,
    String? categoryImage,
  }) async {
    final response = await supabase
        .from('categories')
        .insert({
          'category_name': categoryName,
          'category_name_en': categoryNameEn,
          'category_image': categoryImage,
        })
        .select()
        .single();
    return Category.fromJson(response);
  }

  Future<Category> update({
    required int id,
    required String categoryName,
    String? categoryNameEn,
    String? categoryImage,
  }) async {
    final response = await supabase
        .from('categories')
        .update({
          'category_name': categoryName,
          'category_name_en': categoryNameEn,
          'category_image': categoryImage,
        })
        .eq('id', id)
        .select()
        .single();
    return Category.fromJson(response);
  }

  Future<void> delete(int id) async {
    await supabase.from('categories').delete().eq('id', id);
  }
}
