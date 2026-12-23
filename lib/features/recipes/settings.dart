import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../shared/settings.dart';
import 'application/recipes_service.dart';
import 'domain/recipe_repository_port.dart';
import 'infrastructure/supabase_recipe_repository_adapter.dart';

/// Configuración de la feature recipes: conexión de puertos con adaptadores.
/// Solo lo importan presentation y main.dart, nunca domain ni application.

// ── Inyección de dependencias ──────────────────────────────────────────

/// Puerto → adaptador. Para cambiar de backend (o añadir la caché local),
/// solo se cambia aquí.
final recipeRepositoryProvider = Provider<RecipeRepositoryPort>((ref) {
  return SupabaseRecipeRepositoryAdapter(ref.watch(supabaseClientProvider));
});

final recipesServiceProvider = Provider<RecipesService>((ref) {
  return RecipesService(ref.watch(recipeRepositoryProvider));
});
