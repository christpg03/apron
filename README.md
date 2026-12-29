# Apron

Recetas de cocina guardadas en la nube. Flutter (Android e iOS) + Supabase.

## Puesta en marcha

Necesitas Flutter, Node.js (para la CLI de Supabase, que se ejecuta con `npx`) y `make`.

1. Crea un proyecto gratuito en [Supabase](https://supabase.com).
2. `make setup` y rellena `env/env.json` con la URL y la clave *publishable* (Project Settings → API Keys).
3. `make db-link` para vincular el proyecto (una sola vez).
4. `make db-push` para aplicar las migraciones.
5. `make run`.

`make` sin argumentos muestra todos los comandos.

Por defecto Supabase pide confirmar el correo al crear una cuenta. Para desarrollar puedes desactivarlo en Authentication → Sign In / Providers → Email → *Confirm email*.

La arquitectura y las convenciones están en [CLAUDE.md](CLAUDE.md).
