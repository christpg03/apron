import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/recipe.dart';
import '../settings.dart';

/// Las recetas del usuario. Se cargan al abrir la lista y se recargan
/// después de guardar o borrar.
class RecipesController extends AsyncNotifier<List<Recipe>> {
  @override
  Future<List<Recipe>> build() => ref.read(recipesServiceProvider).getAll();

  Future<void> refresh() async {
    state = await AsyncValue.guard(ref.read(recipesServiceProvider).getAll);
  }

  /// Guarda la receta y actualiza la lista. Si falla, lanza el error para
  /// que la pantalla de edición lo muestre.
  Future<Recipe> save(Recipe recipe) async {
    final saved = await ref.read(recipesServiceProvider).save(recipe);
    await refresh();
    return saved;
  }

  Future<void> delete(String id) async {
    await ref.read(recipesServiceProvider).delete(id);
    await refresh();
  }
}

final recipesControllerProvider =
    AsyncNotifierProvider<RecipesController, List<Recipe>>(
      RecipesController.new,
    );

/// Una receta concreta, para la pantalla de edición.
final recipeProvider = FutureProvider.family<Recipe?, String>((ref, id) {
  return ref.watch(recipesServiceProvider).getById(id);
});
