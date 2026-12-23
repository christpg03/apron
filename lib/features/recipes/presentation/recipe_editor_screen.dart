import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_view.dart';
import '../domain/recipe.dart';
import 'recipes_controller.dart';

/// Crear (sin [recipeId]) o editar una receta. Al guardar o borrar llama a
/// [onDone]; la app decide a dónde volver.
class RecipeEditorScreen extends ConsumerWidget {
  const RecipeEditorScreen({super.key, this.recipeId, required this.onDone});

  final String? recipeId;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = recipeId;
    if (id == null) {
      return _RecipeForm(
        initial: const Recipe(title: ''),
        onDone: onDone,
      );
    }
    return AsyncView(
      value: ref.watch(recipeProvider(id)),
      loading: const Scaffold(body: Center(child: CircularProgressIndicator())),
      data: (recipe) => recipe == null
          ? const Scaffold(
              body: Center(child: Text('Esta receta ya no existe.')),
            )
          : _RecipeForm(initial: recipe, onDone: onDone),
    );
  }
}

class _RecipeForm extends ConsumerStatefulWidget {
  const _RecipeForm({required this.initial, required this.onDone});

  final Recipe initial;
  final VoidCallback onDone;

  @override
  ConsumerState<_RecipeForm> createState() => _RecipeFormState();
}

class _RecipeFormState extends ConsumerState<_RecipeForm> {
  late final _title = TextEditingController(text: widget.initial.title);
  late final _description = TextEditingController(
    text: widget.initial.description,
  );
  late final _servings = TextEditingController(
    text: widget.initial.servings?.toString(),
  );
  late final _minutes = TextEditingController(
    text: widget.initial.totalTime?.inMinutes.toString(),
  );
  // Un ingrediente o paso por línea.
  late final _ingredients = TextEditingController(
    text: widget.initial.ingredients.join('\n'),
  );
  late final _steps = TextEditingController(
    text: widget.initial.steps.join('\n'),
  );

  bool _busy = false;

  RecipesController get _controller =>
      ref.read(recipesControllerProvider.notifier);

  @override
  void dispose() {
    for (final c in [
      _title,
      _description,
      _servings,
      _minutes,
      _ingredients,
      _steps,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Recipe _read() {
    final minutes = int.tryParse(_minutes.text.trim());
    return Recipe(
      id: widget.initial.id,
      title: _title.text,
      description: _description.text,
      servings: int.tryParse(_servings.text.trim()),
      totalTime: minutes == null ? null : Duration(minutes: minutes),
      ingredients: _ingredients.text.split('\n'),
      steps: _steps.text.split('\n'),
      createdAt: widget.initial.createdAt,
    );
  }

  Future<void> _save() => _run(() => _controller.save(_read()));

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Borrar la receta?'),
        content: const Text('No se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _run(() => _controller.delete(widget.initial.id!));
    }
  }

  /// Ejecuta la acción; si va bien vuelve atrás y si falla muestra el error.
  Future<void> _run(Future<Object?> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) widget.onDone();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.initial.isNew;

    return Scaffold(
      appBar: AppBar(
        title: Text(isNew ? 'Nueva receta' : 'Editar receta'),
        actions: [
          if (!isNew)
            IconButton(
              tooltip: 'Borrar',
              icon: const Icon(Icons.delete_outline),
              onPressed: _busy ? null : _delete,
            ),
          IconButton(
            tooltip: 'Guardar',
            icon: const Icon(Icons.check),
            onPressed: _busy ? null : _save,
          ),
        ],
      ),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Título'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _description,
              textCapitalization: TextCapitalization.sentences,
              maxLines: null,
              decoration: const InputDecoration(labelText: 'Descripción'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _servings,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Raciones'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _minutes,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Tiempo (min)',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ingredients,
              maxLines: null,
              minLines: 4,
              decoration: const InputDecoration(
                labelText: 'Ingredientes',
                helperText: 'Uno por línea',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _steps,
              maxLines: null,
              minLines: 4,
              decoration: const InputDecoration(
                labelText: 'Pasos',
                helperText: 'Uno por línea',
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
