import '../../recipes/domain/recipe.dart';

/// Filters by category and a free-text query matched against names,
/// descriptions, region and tags in both English and Myanmar.
List<Recipe> filterRecipes(
  List<Recipe> recipes, {
  String query = '',
  String? categoryId,
}) {
  final q = query.trim().toLowerCase();
  return [
    for (final r in recipes)
      if ((categoryId == null || r.categoryId == categoryId) &&
          (q.isEmpty || _matches(r, q)))
        r,
  ];
}

bool _matches(Recipe r, String q) =>
    r.name.matches(q) ||
    r.description.matches(q) ||
    (r.region?.toLowerCase().contains(q) ?? false) ||
    r.tags.any((t) => t.toLowerCase().contains(q)) ||
    r.ingredients.any((i) => i.name.matches(q));
