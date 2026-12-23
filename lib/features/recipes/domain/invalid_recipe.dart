/// La receta no se puede guardar tal como está. [message] se puede mostrar
/// al usuario.
class InvalidRecipe implements Exception {
  const InvalidRecipe(this.message);

  final String message;

  @override
  String toString() => message;
}
