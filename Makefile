# Comandos del proyecto. `make` sin argumentos muestra la lista.

ENV_FILE := env/env.json
SUPABASE := npx --yes supabase@3
EMULATOR ?= Medium_Phone_API_37.0

# Referencia del proyecto de Supabase, sacada de SUPABASE_URL en env/env.json.
PROJECT_REF = $(shell sed -nE 's|.*"SUPABASE_URL"[^"]*"https://([a-z0-9]+)\.supabase\.co/?".*|\1|p' $(ENV_FILE) 2>/dev/null)

.DEFAULT_GOAL := help
.PHONY: help setup emulator run check apk db-link db-new db-status db-push env-ready

help: ## Muestra esta ayuda
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | sed -E 's/:.*## /\t/' | expand -t 14

setup: ## Instala dependencias y crea env/env.json si no existe
	flutter pub get
	@if [ -f $(ENV_FILE) ]; then echo "$(ENV_FILE) ya existe."; \
	else cp env/env.example.json $(ENV_FILE); \
	echo "Creado $(ENV_FILE): rellena la URL y la clave publishable."; fi

emulator: ## Abre el emulador de Android
	flutter emulators --launch $(EMULATOR)

run: env-ready ## Ejecuta la app
	flutter run --dart-define-from-file=$(ENV_FILE)

check: ## Analiza el código y pasa los tests
	flutter analyze
	flutter test

apk: env-ready ## Compila el APK de debug
	flutter build apk --debug --dart-define-from-file=$(ENV_FILE)

db-link: env-ready ## Vincula con Supabase (una sola vez)
	@$(SUPABASE) projects list >/dev/null 2>&1 || $(SUPABASE) login
	@ls supabase/config.* >/dev/null 2>&1 || $(SUPABASE) init
	$(SUPABASE) link --project-ref $(PROJECT_REF)

db-new: ## Crea una migración: make db-new name=add_photos
	@[ -n "$(name)" ] || { echo "Falta el nombre: make db-new name=add_photos"; exit 1; }
	$(SUPABASE) migration new $(name)

db-status: ## Muestra qué migraciones están aplicadas
	$(SUPABASE) migration list --remote

db-push: ## Aplica las migraciones pendientes
	$(SUPABASE) db push --remote

# Falla con un mensaje claro si env/env.json no existe o no está relleno.
env-ready:
	@[ -f $(ENV_FILE) ] || { echo "Falta $(ENV_FILE). Ejecuta: make setup"; exit 1; }
	@[ -n "$(PROJECT_REF)" ] || { echo "SUPABASE_URL no es válida en $(ENV_FILE)."; exit 1; }
	@! grep -q '<' $(ENV_FILE) || { echo "Quedan valores sin rellenar en $(ENV_FILE)."; exit 1; }
