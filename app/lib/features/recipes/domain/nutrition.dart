/// Estimated nutrition for one serving of a recipe.
class Nutrition {
  const Nutrition({required this.caloriesPerServing, this.basis});

  /// Returns null when [json] is missing or has no positive calorie value, so
  /// recipes without nutrition information keep working.
  static Nutrition? fromJson(Object? json) {
    if (json is! Map) return null;
    final kcal = json['caloriesPerServing'];
    if (kcal is! num || kcal <= 0) return null;
    return Nutrition(
      caloriesPerServing: kcal.toDouble(),
      basis: json['basis'] as String?,
    );
  }

  /// Energy per serving in kcal. Independent of the selected serving count.
  final double caloriesPerServing;

  /// How the estimate was made (data source, assumptions, exclusions).
  final String? basis;

  /// Total recipe energy for [servings] servings.
  double totalCalories(int servings) => caloriesPerServing * servings;
}
