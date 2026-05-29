import 'package:wheretofind/core/services/supabase_service.dart';
import 'package:wheretofind/data/models/district.dart';

class DistrictRepository {
  Future<List<District>> fetchAll() async {
    final response = await supabase
        .from('districts')
        .select()
        .order('district_name', ascending: true);
    return (response as List)
        .map((json) => District.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
