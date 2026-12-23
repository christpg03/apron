import 'package:apron/features/recipes/domain/recipe.dart';
import 'package:apron/features/recipes/domain/recipe_repository_port.dart';

/// Repositorio FALSO en memoria: implementa el puerto sin Supabase.
/// Asigna ids como lo haría la base de datos.
class FakeRecipeRepository implements RecipeRepositoryPort {
  FakeRecipeRepository([List<Recipe> initial = const []])
    : recipes = {for (final r in initial) r.id!: r};

  final Map<String, Recipe> recipes;
  Recipe? lastSaved;
  int _nextId = 1;

  @override
  Future<List<Recipe>> getAll() async => recipes.values.toList();

  @override
  Future<Recipe?> getById(String id) async => recipes[id];

  @override
  Future<Recipe> save(Recipe recipe) async {
    final saved = recipe.isNew ? recipe.copyWith(id: 'r${_nextId++}') : recipe;
    lastSaved = saved;
    recipes[saved.id!] = saved;
    return saved;
  }

  @override
  Future<void> delete(String id) async => recipes.remove(id);
}
