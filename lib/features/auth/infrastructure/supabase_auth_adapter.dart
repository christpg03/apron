import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/app_user.dart';
import '../domain/auth_port.dart';

/// ADAPTADOR: cuentas y sesiones con Supabase Auth.
class SupabaseAuthAdapter implements AuthPort {
  SupabaseAuthAdapter(this._client);

  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  @override
  AppUser? get currentUser => _toAppUser(_auth.currentUser);

  @override
  Stream<AppUser?> watchUser() =>
      _auth.onAuthStateChange.map((state) => _toAppUser(state.session?.user));

  @override
  Future<void> signIn({required String email, required String password}) =>
      _guard(() => _auth.signInWithPassword(email: email, password: password));

  @override
  Future<void> signUp({required String email, required String password}) =>
      _guard(() => _auth.signUp(email: email, password: password));

  @override
  Future<void> signOut() => _guard(_auth.signOut);

  /// Traduce los errores de Supabase al error del dominio.
  Future<void> _guard(Future<Object?> Function() action) async {
    try {
      await action();
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    }
  }

  static AppUser? _toAppUser(User? user) =>
      user == null ? null : AppUser(id: user.id, email: user.email);
}
