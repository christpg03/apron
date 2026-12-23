import 'dart:async';

import 'package:apron/features/auth/domain/app_user.dart';
import 'package:apron/features/auth/domain/auth_port.dart';

/// Autenticación FALSA: guarda las cuentas en memoria.
class FakeAuth implements AuthPort {
  final accounts = <String, String>{}; // correo → contraseña
  final _users = StreamController<AppUser?>.broadcast();
  AppUser? _current;

  @override
  AppUser? get currentUser => _current;

  @override
  Stream<AppUser?> watchUser() => _users.stream;

  @override
  Future<void> signIn({required String email, required String password}) async {
    if (accounts[email] != password) {
      throw const AuthFailure('Correo o contraseña incorrectos.');
    }
    _setUser(AppUser(id: email, email: email));
  }

  @override
  Future<void> signUp({required String email, required String password}) async {
    accounts[email] = password;
    _setUser(AppUser(id: email, email: email));
  }

  @override
  Future<void> signOut() async => _setUser(null);

  void _setUser(AppUser? user) {
    _current = user;
    _users.add(user);
  }
}
