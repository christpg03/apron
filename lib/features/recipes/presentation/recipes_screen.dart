import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_view.dart';
import '../domain/recipe.dart';
import 'recipes_controller.dart';

/// La lista de recetas. No conoce el router ni la autenticación: la app le
/// dice qué hacer al abrir una receta, crear una nueva o cerrar sesión.
class RecipesScreen extends ConsumerWidget {
  const RecipesScreen({
    super.key,
    required this.onOpen,
    required this.onCreate,
    required this.onSignOut,
  });

  final void Function(Recipe recipe) onOpen;
  final VoidCallback onCreate;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipes = ref.watch(recipesControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis recetas'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: onSignOut,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: onCreate,
        icon: const Icon(Icons.add),
        label: const Text('Nueva receta'),
      ),
      body: RefreshIndicator(
        onRefresh: ref.read(recipesControllerProvider.notifier).refresh,
        child: AsyncView(
          value: recipes,
          data: (list) => list.isEmpty
              ? const _EmptyRecipes()
              : ListView.separated(
                  padding: const EdgeInsets.only(bottom: 96),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final recipe = list[i];
                    return ListTile(
                      title: Text(recipe.title),
                      subtitle: _subtitle(recipe),
                      onTap: () => onOpen(recipe),
                    );
                  },
                ),
        ),
      ),
    );
  }

  static Widget? _subtitle(Recipe recipe) {
    final parts = [
      if (recipe.totalTime != null) '${recipe.totalTime!.inMinutes} min',
      if (recipe.servings != null) '${recipe.servings} raciones',
      if (recipe.ingredients.isNotEmpty)
        '${recipe.ingredients.length} ingredientes',
    ];
    return parts.isEmpty ? null : Text(parts.join(' · '));
  }
}

class _EmptyRecipes extends StatelessWidget {
  const _EmptyRecipes();

  @override
  Widget build(BuildContext context) {
    // ListView para que el gesto de "tirar para recargar" funcione también
    // con la lista vacía.
    return ListView(
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 80),
        Text(
          'Todavía no tienes recetas.\nPonte el delantal y crea la primera.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }
}
