import 'package:apron/features/recipes/application/recipes_service.dart';
import 'package:apron/features/recipes/domain/invalid_recipe.dart';
import 'package:apron/features/recipes/domain/recipe.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  late FakeRecipeRepository repository;
  late RecipesService service;

  setUp(() {
    repository = FakeRecipeRepository();
    service = RecipesService(repository);
  });

  group('save', () {
    test('una receta nueva recibe un id', () async {
      final saved = await service.save(const Recipe(title: 'Tortilla'));

      expect(saved.id, isNotNull);
      expect(await service.getById(saved.id!), isNotNull);
    });

    test('limpia espacios y quita las líneas vacías', () async {
      await service.save(
        const Recipe(
          title: '  Tortilla  ',
          description: '   ',
          ingredients: ['4 huevos ', '', '  ', ' 2 patatas'],
          steps: ['Batir', '\t', 'Cuajar'],
        ),
      );

      final saved = repository.lastSaved!;
      expect(saved.title, 'Tortilla');
      expect(saved.description, isNull);
      expect(saved.ingredients, ['4 huevos', '2 patatas']);
      expect(saved.steps, ['Batir', 'Cuajar']);
    });

    test('sin título no se guarda', () async {
      await expectLater(
        service.save(const Recipe(title: '   ')),
        throwsA(isA<InvalidRecipe>()),
      );
      expect(repository.lastSaved, isNull);
    });

    test('las raciones deben ser mayores que 0', () async {
      await expectLater(
        service.save(const Recipe(title: 'Tortilla', servings: 0)),
        throwsA(isA<InvalidRecipe>()),
      );
    });

    test('una receta existente se actualiza sin cambiar su id', () async {
      final created = await service.save(const Recipe(title: 'Tortilla'));
      final updated = await service.save(
        created.copyWith(title: 'Tortilla de patatas'),
      );

      expect(updated.id, created.id);
      expect(await service.getAll(), hasLength(1));
    });
  });

  test('delete borra la receta', () async {
    final created = await service.save(const Recipe(title: 'Tortilla'));

    await service.delete(created.id!);

    expect(await service.getAll(), isEmpty);
  });
}
