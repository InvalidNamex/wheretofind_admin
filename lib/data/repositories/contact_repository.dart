import 'package:wheretofind/core/services/supabase_service.dart';
import 'package:wheretofind/data/models/contact_info.dart';

class ContactRepository {
  Future<ContactInfo?> fetch() async {
    final response = await supabase
        .from('contact')
        .select()
        .limit(1)
        .maybeSingle();
    if (response == null) return null;
    return ContactInfo.fromJson(response);
  }

  Future<ContactInfo> upsert({
    int? id,
    String? phoneOne,
    String? phoneTwo,
    String? facebook,
    String? instagram,
    String? tiktok,
    String? whatsapp,
    String? telegram,
    String? email,
  }) async {
    final data = <String, dynamic>{
      'phone_one': phoneOne,
      'phone_two': phoneTwo,
      'facebook': facebook,
      'instagram': instagram,
      'tiktok': tiktok,
      'whatsapp': whatsapp,
      'telegram': telegram,
      'email': email,
    };
    if (id != null) {
      data['id'] = id;
    }
    final response = await supabase
        .from('contact')
        .upsert(data)
        .select()
        .single();
    return ContactInfo.fromJson(response);
  }
}
