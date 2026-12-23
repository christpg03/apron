import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/presentation/auth_controller.dart';
import 'features/auth/presentation/sign_in_screen.dart';
import 'features/recipes/presentation/recipe_editor_screen.dart';
import 'features/recipes/presentation/recipes_controller.dart';
import 'features/recipes/presentation/recipes_screen.dart';

/// Rutas de la app. Cada pantalla tiene una dirección, como en una web.
abstract final class _Routes {
  static const signIn = '/sign-in';
  static const recipes = '/recipes';
  static const newRecipe = '/recipes/new';
  static String recipe(String id) => '/recipes/$id';
}

/// El router. Sin sesión, cualquier ruta lleva a /sign-in; con sesión,
/// /sign-in lleva a las recetas. Se vuelve a evaluar al iniciar o cerrar
/// sesión gracias a [refreshListenable].
final _routerProvider = Provider<GoRouter>((ref) {
  final signedIn = ValueNotifier(ref.read(initialUserProvider) != null);
  ref.listen(currentUserProvider, (_, user) {
    signedIn.value = user.value != null;
    // Las recetas en memoria eran del usuario anterior.
    ref.invalidate(recipesControllerProvider);
  });

  final router = GoRouter(
    initialLocation: _Routes.recipes,
    refreshListenable: signedIn,
    redirect: (context, state) {
      final atSignIn = state.matchedLocation == _Routes.signIn;
      if (!signedIn.value) return atSignIn ? null : _Routes.signIn;
      return atSignIn ? _Routes.recipes : null;
    },
    routes: [
      GoRoute(path: _Routes.signIn, builder: (_, _) => const SignInScreen()),
      GoRoute(
        path: _Routes.recipes,
        builder: (context, _) => RecipesScreen(
          onOpen: (recipe) => context.push(_Routes.recipe(recipe.id!)),
          onCreate: () => context.push(_Routes.newRecipe),
          onSignOut: ref.read(signOutProvider),
        ),
        routes: [
          // 'new' va antes que ':id' para que no se tome como un id.
          GoRoute(
            path: 'new',
            builder: (context, _) =>
                RecipeEditorScreen(onDone: () => context.pop()),
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) => RecipeEditorScreen(
              recipeId: state.pathParameters['id'],
              onDone: () => context.pop(),
            ),
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    signedIn.dispose();
  });
  return router;
});

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Apron',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: ref.watch(_routerProvider),
    );
  }
}
