/// El usuario con sesión iniciada. Dart puro.
class AppUser {
  const AppUser({required this.id, this.email});

  /// Identificador estable que asigna el proveedor de autenticación.
  final String id;
  final String? email;

  @override
  bool operator ==(Object other) => other is AppUser && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
