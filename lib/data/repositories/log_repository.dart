import 'package:wheretofind/core/services/supabase_service.dart';

class LogRepository {
  Future<void> logView(int vendorId) async {
    await supabase.from('log').insert({'vendor': vendorId});
  }

  Future<int> getVisitCount(int vendorId) async {
    final response = await supabase
        .from('log')
        .select('id')
        .eq('vendor', vendorId);
    return (response as List).length;
  }

  /// Fetch all log rows between [from] and [to], with vendor details.
  Future<List<Map<String, dynamic>>> getLogsBetween(
    DateTime from,
    DateTime to,
  ) async {
    const pageSize = 1000;
    final allRows = <Map<String, dynamic>>[];
    var fromIndex = 0;

    while (true) {
      final response = await supabase
          .from('log')
          .select('*, vendors!inner(id, business_name, business_name_en)')
          .gte('created_at', from.toIso8601String())
          .lte('created_at', to.toIso8601String())
          .order('created_at', ascending: true)
          .range(fromIndex, fromIndex + pageSize - 1);

      final page = List<Map<String, dynamic>>.from(response);
      allRows.addAll(page);

      if (page.length < pageSize) {
        break;
      }
      fromIndex += pageSize;
    }

    return allRows;
  }

  /// Get total view count across all vendors.
  Future<int> getTotalViews() async {
    final response = await supabase
        .from('log')
        .select('id')
        .count();
    return response.count;
  }

  /// Count views between two dates.
  Future<int> getViewCountBetween(DateTime from, DateTime to) async {
    final response = await supabase
        .from('log')
        .select('id')
        .gte('created_at', from.toIso8601String())
        .lte('created_at', to.toIso8601String())
        .count();
    return response.count;
  }
}
