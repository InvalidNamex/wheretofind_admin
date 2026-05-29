import 'package:wheretofind/core/services/supabase_service.dart';
import 'package:wheretofind/data/models/promotion.dart';

class PromotionRepository {
  static const _select = '*, vendors(id, business_name, business_name_en)';

  Future<List<Promotion>> fetchAll() async {
    final response = await supabase
        .from('promotions')
        .select(_select)
        .order('start_date', ascending: false);
    return (response as List)
        .map((json) => Promotion.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<Promotion> insert(Map<String, dynamic> data) async {
    final response = await supabase
        .from('promotions')
        .insert(data)
        .select(_select)
        .single();
    return Promotion.fromJson(response);
  }

  Future<Promotion> update(int id, Map<String, dynamic> data) async {
    final response = await supabase
        .from('promotions')
        .update(data)
        .eq('id', id)
        .select(_select)
        .single();
    return Promotion.fromJson(response);
  }

  Future<void> delete(int id) async {
    await supabase.from('promotions').delete().eq('id', id);
  }
}
