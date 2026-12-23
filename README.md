# Apron

Recetas de cocina guardadas en la nube. Flutter (Android e iOS) + Supabase.

## Puesta en marcha

1. Crea un proyecto gratuito en [Supabase](https://supabase.com).
2. En **SQL Editor**, ejecuta `supabase/migrations/20261221000000_create_recipes.sql`.
3. Copia `env/env.example.json` a `env/env.json` y rellena la URL y la clave *publishable* (Project Settings → API).
4. Ejecuta:

```bash
flutter pub get
flutter run --dart-define-from-file=env/env.json
```

Por defecto Supabase pide confirmar el correo al crear una cuenta. Para desarrollar puedes desactivarlo en Authentication → Sign In / Providers → Email → *Confirm email*.

La arquitectura y las convenciones están en [CLAUDE.md](CLAUDE.md).
