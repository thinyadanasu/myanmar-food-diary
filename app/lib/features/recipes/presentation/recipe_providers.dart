import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/asset_recipe_repository.dart';
import '../domain/recipe_repository.dart';

final recipeRepositoryProvider = Provider<RecipeRepository>(
  (ref) => AssetRecipeRepository(),
);

final recipeCatalogProvider = FutureProvider<RecipeCatalog>(
  (ref) => ref.watch(recipeRepositoryProvider).load(),
);
