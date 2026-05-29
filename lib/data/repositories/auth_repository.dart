import 'package:wheretofind/core/services/supabase_service.dart';

class AuthRepository {
  /// Returns `true` if a matching employee row is found.
  /// Throws an [Exception] if no employee matches the credentials.
  Future<bool> login({
    required String username,
    required String password,
  }) async {
    final response = await supabase
        .from('employee')
        .select()
        .eq('username', username)
        .eq('password', password)
        .maybeSingle();

    if (response == null) {
      throw Exception('Invalid username or password.');
    }
    return true;
  }
}
