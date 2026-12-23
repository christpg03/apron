import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Configuración de la feature shared: la conexión con Supabase, que
/// comparten todas las features que guardan datos en la nube.
/// Solo lo importan presentation, el settings.dart de otras features y
/// main.dart, nunca domain ni application.
abstract final class SharedSettings {
  /// Variables de entorno, fijadas al compilar:
  /// flutter run --dart-define-from-file=env/env.json
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  /// Se llama una vez desde main.dart antes de arrancar la app.
  static Future<void> initialize() async {
    if (supabaseUrl.isEmpty || supabasePublishableKey.isEmpty) {
      throw StateError(
        'Faltan las claves de Supabase. Ejecuta la app con '
        '--dart-define-from-file=env/env.json (ver env/env.example.json).',
      );
    }
    await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabasePublishableKey,
    );
  }
}

// ── Inyección de dependencias ──────────────────────────────────────────

/// El cliente de Supabase, ya inicializado en [SharedSettings.initialize].
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});
