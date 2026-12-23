import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/recipe.dart';
import '../domain/recipe_repository_port.dart';

/// ADAPTADOR: recetas en la tabla `recipes` de Supabase.
/// El esquema y las políticas de acceso están en supabase/migrations.
/// Las políticas (RLS) hacen que cada usuario solo vea y toque sus recetas.
class SupabaseRecipeRepositoryAdapter implements RecipeRepositoryPort {
  SupabaseRecipeRepositoryAdapter(this._client);

  final SupabaseClient _client;

  static const _table = 'recipes';

  @override
  Future<List<Recipe>> getAll() async {
    final rows = await _client
        .from(_table)
        .select()
        .order('created_at', ascending: false);
    return rows.map(_fromRow).toList();
  }

  @override
  Future<Recipe?> getById(String id) async {
    final row = await _client.from(_table).select().eq('id', id).maybeSingle();
    return row == null ? null : _fromRow(row);
  }

  @override
  Future<Recipe> save(Recipe recipe) async {
    final query = recipe.isNew
        ? _client.from(_table).insert(_toRow(recipe))
        : _client.from(_table).update(_toRow(recipe)).eq('id', recipe.id!);
    return _fromRow(await query.select().single());
  }

  @override
  Future<void> delete(String id) => _client.from(_table).delete().eq('id', id);

  // ── Conversión fila ↔ modelo ──────────────────────────────────────────

  /// Sin id, user_id ni fechas: los rellena la base de datos.
  static Map<String, Object?> _toRow(Recipe r) => {
    'title': r.title,
    'description': r.description,
    'ingredients': r.ingredients,
    'steps': r.steps,
    'servings': r.servings,
    'total_minutes': r.totalTime?.inMinutes,
  };

  static Recipe _fromRow(Map<String, dynamic> row) {
    final minutes = row['total_minutes'] as int?;
    return Recipe(
      id: row['id'] as String,
      title: row['title'] as String,
      description: row['description'] as String?,
      ingredients: List<String>.from(row['ingredients'] as List? ?? const []),
      steps: List<String>.from(row['steps'] as List? ?? const []),
      servings: row['servings'] as int?,
      totalTime: minutes == null ? null : Duration(minutes: minutes),
      createdAt: DateTime.tryParse(row['created_at'] as String? ?? ''),
      updatedAt: DateTime.tryParse(row['updated_at'] as String? ?? ''),
    );
  }
}
