import '../../categories/domain/category.dart';
import 'recipe.dart';

class RecipeCatalog {
  const RecipeCatalog({required this.categories, required this.recipes});

  final List<Category> categories;
  final List<Recipe> recipes;

  Recipe? get featured {
    for (final r in recipes) {
      if (r.featured) return r;
    }
    return recipes.isEmpty ? null : recipes.first;
  }

  Recipe? byId(String id) {
    for (final r in recipes) {
      if (r.id == id) return r;
    }
    return null;
  }
}

abstract class RecipeRepository {
  Future<RecipeCatalog> load();
}
