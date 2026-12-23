import '../domain/app_user.dart';
import '../domain/auth_port.dart';

/// Lógica de la autenticación: valida los datos antes de llamar al puerto.
class AuthService {
  AuthService(this._auth);

  final AuthPort _auth;

  /// Longitud mínima de la contraseña (la misma que exige Supabase).
  static const minPasswordLength = 6;

  AppUser? get currentUser => _auth.currentUser;

  Stream<AppUser?> watchUser() => _auth.watchUser();

  Future<void> signIn({required String email, required String password}) async {
    await _auth.signIn(email: _validEmail(email), password: password);
  }

  Future<void> signUp({required String email, required String password}) async {
    if (password.length < minPasswordLength) {
      throw const AuthFailure(
        'La contraseña debe tener al menos $minPasswordLength caracteres.',
      );
    }
    await _auth.signUp(email: _validEmail(email), password: password);
  }

  Future<void> signOut() => _auth.signOut();

  String _validEmail(String email) {
    final trimmed = email.trim();
    if (!trimmed.contains('@')) {
      throw const AuthFailure('Escribe un correo válido.');
    }
    return trimmed;
  }
}
