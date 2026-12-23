import 'package:apron/features/auth/application/auth_service.dart';
import 'package:apron/features/auth/domain/auth_port.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  late FakeAuth auth;
  late AuthService service;

  setUp(() {
    auth = FakeAuth();
    service = AuthService(auth);
  });

  test('signUp quita los espacios del correo', () async {
    await service.signUp(email: '  ana@example.com ', password: 'secreta');

    expect(auth.accounts.keys, ['ana@example.com']);
    expect(service.currentUser?.email, 'ana@example.com');
  });

  test('signUp rechaza contraseñas cortas sin llamar al puerto', () async {
    await expectLater(
      service.signUp(email: 'ana@example.com', password: '123'),
      throwsA(isA<AuthFailure>()),
    );
    expect(auth.accounts, isEmpty);
  });

  test('signIn rechaza un correo sin @', () async {
    await expectLater(
      service.signIn(email: 'ana', password: 'secreta'),
      throwsA(isA<AuthFailure>()),
    );
  });

  test('watchUser avisa al iniciar y cerrar sesión', () async {
    auth.accounts['ana@example.com'] = 'secreta';
    final emitted = service.watchUser().map((u) => u?.email).take(2).toList();

    await service.signIn(email: 'ana@example.com', password: 'secreta');
    await service.signOut();

    expect(await emitted, ['ana@example.com', null]);
  });
}
