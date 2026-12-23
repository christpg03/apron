import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/app_user.dart';
import '../settings.dart';

/// El usuario con sesión iniciada (null si no hay sesión). Empieza con el
/// usuario actual y se actualiza al iniciar o cerrar sesión.
final currentUserProvider = StreamProvider<AppUser?>((ref) async* {
  final auth = ref.watch(authServiceProvider);
  yield auth.currentUser;
  yield* auth.watchUser();
});

/// El usuario al abrir la app, leído sin esperar: Supabase recupera la
/// sesión guardada al inicializarse. Evita mostrar un instante la pantalla
/// de acceso cuando ya hay sesión.
final initialUserProvider = Provider<AppUser?>((ref) {
  return ref.watch(authServiceProvider).currentUser;
});

/// Las acciones de la pantalla de acceso. El estado es la operación en
/// curso: cargando, error (para mostrarlo) o terminada.
class SignInController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> signIn(String email, String password) => _run(
    () =>
        ref.read(authServiceProvider).signIn(email: email, password: password),
  );

  Future<void> signUp(String email, String password) => _run(
    () =>
        ref.read(authServiceProvider).signUp(email: email, password: password),
  );

  Future<void> _run(Future<void> Function() action) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
  }
}

final signInControllerProvider = AsyncNotifierProvider<SignInController, void>(
  SignInController.new,
);

/// Cerrar sesión, para usarlo desde cualquier pantalla.
final signOutProvider = Provider<Future<void> Function()>((ref) {
  return ref.watch(authServiceProvider).signOut;
});
