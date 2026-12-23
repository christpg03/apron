import 'app_user.dart';

/// PUERTO: quién gestiona las cuentas y las sesiones.
abstract interface class AuthPort {
  /// El usuario actual, o null si no hay sesión.
  AppUser? get currentUser;

  /// Emite cada vez que se inicia o se cierra sesión.
  Stream<AppUser?> watchUser();

  Future<void> signIn({required String email, required String password});

  /// Crea la cuenta. Según la configuración del proveedor, puede hacer falta
  /// confirmar el correo antes de poder iniciar sesión.
  Future<void> signUp({required String email, required String password});

  Future<void> signOut();
}

/// Error de autenticación con un mensaje que se puede mostrar al usuario.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
