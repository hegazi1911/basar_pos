import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app/supabase_config.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import 'row_mapping.dart';

/// Live auth. A PIN is the identity: email `<pin>@basar.local`, password
/// `<pin>basar`. The staff row is found through auth.uid(), which is exactly
/// what the row level security policies key off.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Staff>> accounts() async => const <Staff>[];

  @override
  Future<Staff> signIn(String staffId) async {
    throw UnsupportedError('live sign-in uses a PIN');
  }

  @override
  Future<Staff> signInWithPin({
    required StaffRole role,
    required String pin,
  }) async {
    final AuthResponse response = await _client.auth.signInWithPassword(
      email: SupabaseConfig.emailForPin(pin),
      password: SupabaseConfig.passwordForPin(pin),
    );
    final User? user = response.user;
    if (user == null) {
      throw StateError('الدخول فشل');
    }
    final dynamic row = await _client
        .from('staff')
        .select('id, name, role, shift, salary, status, branch:branches(name)')
        .eq('id', user.id)
        .maybeSingle();
    if (row == null) {
      await _client.auth.signOut();
      throw StateError('مفيش موظف مربوط بالحساب ده');
    }
    return staffFromRow(row);
  }

  @override
  Future<void> signOut() => _client.auth.signOut();

}
