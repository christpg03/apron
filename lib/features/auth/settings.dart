import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../shared/settings.dart';
import 'application/auth_service.dart';
import 'domain/auth_port.dart';
import 'infrastructure/supabase_auth_adapter.dart';

/// Configuración de la feature auth: conexión de puertos con adaptadores.
/// Solo lo importan presentation y main.dart, nunca domain ni application.

// ── Inyección de dependencias ──────────────────────────────────────────

final authPortProvider = Provider<AuthPort>((ref) {
  return SupabaseAuthAdapter(ref.watch(supabaseClientProvider));
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref.watch(authPortProvider));
});
