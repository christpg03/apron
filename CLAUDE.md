# Apron

App para guardar recetas de cocina en la nube, hecha con Flutter para **Android e iOS** desde el principio.
Identificador de la app: `dev.christianpg.apron`. Paquete Dart: `apron`.
Backend: **Supabase** (Auth + Postgres; más adelante Storage para las fotos).

Se desarrolla en Linux: Android se compila y prueba aquí. iOS necesita macOS con Xcode (o un CI con macOS), pero el código de `lib/` es el mismo. Cada feature se diseña para las dos plataformas.

## Arquitectura

Arquitectura hexagonal (puertos y adaptadores), organizada por funcionalidad (*feature-first*).
Es la misma arquitectura que Calm (`../music-player`). Estas decisiones se tomaron de forma deliberada: no las cambies sin consultarlo antes.

```
lib/
├── main.dart                 punto de entrada; inicializa Supabase
├── app.dart                  MaterialApp, tema y rutas (go_router); conecta las features
├── core/                     columna vertebral del proyecto
└── features/
    ├── shared/               lo que comparten varias features (cliente de Supabase)
    ├── auth/                 cuentas y sesión
    └── recipes/              recetas
        ├── settings.dart
        ├── domain/
        ├── application/
        ├── infrastructure/
        └── presentation/
```

### Capas de cada feature

- **domain/**: modelos y **puertos** (`abstract interface class`). Solo Dart puro: no importa Flutter ni paquetes externos (tampoco Supabase).
- **application/**: lógica de negocio en servicios (`*_service.dart`). Solo conoce `domain`: usa los puertos, nunca los adaptadores.
- **infrastructure/**: **adaptadores** (`*_adapter.dart`) que implementan los puertos con elementos externos: Supabase, plugins, APIs del sistema. Es la única capa que toca paquetes externos. Traduce los errores del paquete a errores del dominio (por ejemplo, `AuthException` → `AuthFailure`).
- **presentation/**: widgets y controllers de Riverpod (el estado de la UI). Llama a `application`; nunca a `infrastructure`.

Regla de dependencias: `presentation → application → domain ← infrastructure`.

### settings.dart (en la raíz de cada feature)

Es el punto de conexión (*composition root*) de la feature. Contiene:
- la inyección de dependencias, es decir, los providers de Riverpod que conectan cada puerto con su adaptador (aquí se elige el adaptador según la plataforma si hace falta: Android o iOS);
- las constantes de la feature;
- las variables de entorno, que se fijan al compilar (`String.fromEnvironment`, `--dart-define-from-file`);
- la inicialización de la feature, si la necesita (se llama desde `main.dart`).

Solo lo importan `presentation`, `main.dart` y el `settings.dart` de otra feature (para reutilizar, por ejemplo, `supabaseClientProvider` de `shared`). Nunca `domain` ni `application`.

### core frente a shared

- **core/**: lo genérico y estructural, que podría convertirse en una librería (tema, utilidades, widgets base). No contiene lógica de negocio de Apron. No importa nada de `features/`.
- **features/shared/**: lógica, modelos y servicios compartidos entre features. Tiene las mismas capas que cualquier feature (se crean cuando hacen falta). Algo pasa a `shared` solo cuando lo necesitan dos o más features.
- Cualquier feature puede importar `core` y `shared`. `shared` no importa otras features. Una feature nunca importa la `infrastructure` ni la `presentation` de otra: las conecta `app.dart` (por ejemplo, al cambiar de usuario invalida las recetas).

### Convenciones

- Nombres de archivo: `*_service.dart` (application) y `*_adapter.dart` (infrastructure). No se usan casos de uso (`use_case`).
- Los modelos son inmutables y se modifican con `copyWith`.
- Los widgets de Material se importan desde `package:material_ui/material_ui.dart`, no desde `flutter/material.dart`.
- Los puertos se crean solo donde hay una dependencia externa. La lógica pura no necesita interfaces.
- Las pantallas no conocen el router: reciben callbacks (`onOpen`, `onDone`…) y `app.dart` decide la navegación.
- Plugins nuevos: comprobar antes en pub.dev que soporten Android **e** iOS.
- Permisos y capacidades nativas se añaden a la vez en `android/app/src/main/AndroidManifest.xml` y en `ios/Runner/Info.plist`.

## Supabase

- Claves: `env/env.json` (no va a git). Plantilla en `env/env.example.json`. Se usa la clave *publishable* (o *anon*), nunca la *service_role*.
- Esquema: `supabase/migrations/`. Cada cambio de esquema es una migración nueva; no se editan las ya aplicadas.
- Toda tabla con datos de usuario tiene **Row Level Security** activado y políticas por `auth.uid()`.
- Plan gratuito: el proyecto se pausa tras 7 días sin peticiones a la base de datos (se reactiva desde el panel sin perder datos).

## Tests

`test/` refleja la estructura de `lib/`: `test/core/...` y `test/features/<feature>/...`.
Para probar la lógica se usan adaptadores falsos que implementan los puertos (`test/features/<feature>/fakes.dart`). Los tests no se conectan a Supabase.

## Marca

Pendiente. Los colores de `lib/core/theme/app_colors.dart` son provisionales (tomate, crema, carbón, albahaca).

## Comandos

Están en el `Makefile` (`make` muestra la lista):

```bash
make check                  # flutter analyze + flutter test
make run                    # ejecuta la app con env/env.json
make db-new name=add_photos # crea una migración
make db-push                # aplica las migraciones pendientes
```

## Git

Commits semánticos (Conventional Commits): `feat(scope)`, `fix`, `test`, `build(deps)`, `chore`… El *scope* es la feature o `core`.
Cada commit debe tener un solo propósito y dejar la app compilando.
