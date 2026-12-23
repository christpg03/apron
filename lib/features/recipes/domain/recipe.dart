/// Una receta. Dart puro: no conoce Flutter ni ningún paquete externo.
class Recipe {
  const Recipe({
    this.id,
    required this.title,
    this.description,
    this.ingredients = const [],
    this.steps = const [],
    this.servings,
    this.totalTime,
    this.createdAt,
    this.updatedAt,
  });

  /// Lo asigna la nube al guardar por primera vez. null = receta nueva.
  final String? id;
  final String title;
  final String? description;

  /// Un ingrediente por elemento, tal como lo escribe el usuario
  /// ("200 g de harina").
  final List<String> ingredients;

  /// Los pasos, en orden.
  final List<String> steps;

  /// Raciones.
  final int? servings;

  /// Tiempo total de preparación.
  final Duration? totalTime;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isNew => id == null;

  /// Copia con algunos campos cambiados. Los campos opcionales no se pueden
  /// poner a null con copyWith; de momento no hace falta.
  Recipe copyWith({
    String? id,
    String? title,
    String? description,
    List<String>? ingredients,
    List<String>? steps,
    int? servings,
    Duration? totalTime,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Recipe(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    ingredients: ingredients ?? this.ingredients,
    steps: steps ?? this.steps,
    servings: servings ?? this.servings,
    totalTime: totalTime ?? this.totalTime,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
