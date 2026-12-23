import 'recipe.dart';

/// PUERTO: dónde se guardan las recetas del usuario.
abstract interface class RecipeRepositoryPort {
  /// Las recetas del usuario actual, de la más reciente a la más antigua.
  Future<List<Recipe>> getAll();

  Future<Recipe?> getById(String id);

  /// Crea la receta si es nueva o la actualiza si ya existe.
  /// Devuelve la receta tal como quedó guardada (con id y fechas).
  Future<Recipe> save(Recipe recipe);

  Future<void> delete(String id);
}
