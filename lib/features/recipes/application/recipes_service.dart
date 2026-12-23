import '../domain/invalid_recipe.dart';
import '../domain/recipe.dart';
import '../domain/recipe_repository_port.dart';

/// Lógica de las recetas: limpia y valida antes de guardar.
class RecipesService {
  RecipesService(this._recipes);

  final RecipeRepositoryPort _recipes;

  Future<List<Recipe>> getAll() => _recipes.getAll();

  Future<Recipe?> getById(String id) => _recipes.getById(id);

  /// Quita espacios sobrantes y líneas vacías, y exige un título.
  /// Lanza [InvalidRecipe] si la receta no es válida.
  Future<Recipe> save(Recipe recipe) async {
    final title = recipe.title.trim();
    if (title.isEmpty) {
      throw const InvalidRecipe('La receta necesita un título.');
    }
    final servings = recipe.servings;
    if (servings != null && servings <= 0) {
      throw const InvalidRecipe('Las raciones deben ser mayores que 0.');
    }

    return await _recipes.save(
      Recipe(
        id: recipe.id,
        title: title,
        description: _blankToNull(recipe.description),
        ingredients: _cleanLines(recipe.ingredients),
        steps: _cleanLines(recipe.steps),
        servings: servings,
        totalTime: recipe.totalTime,
        createdAt: recipe.createdAt,
        updatedAt: recipe.updatedAt,
      ),
    );
  }

  Future<void> delete(String id) => _recipes.delete(id);

  static List<String> _cleanLines(List<String> lines) => [
    for (final line in lines)
      if (line.trim().isNotEmpty) line.trim(),
  ];

  static String? _blankToNull(String? text) {
    final trimmed = text?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
