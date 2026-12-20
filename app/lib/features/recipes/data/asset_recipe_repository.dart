import 'dart:convert';

import 'package:flutter/services.dart';

import '../../categories/domain/category.dart';
import '../domain/recipe.dart';
import '../domain/recipe_repository.dart';

/// Loads recipes bundled from content/ (see tool/sync_content.dart).
class AssetRecipeRepository implements RecipeRepository {
  AssetRecipeRepository({
    AssetBundle? bundle,
    this.contentDir = 'assets/content',
  }) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final String contentDir;

  Future<Map<String, dynamic>> _readJson(String path) async =>
      jsonDecode(await _bundle.loadString('$contentDir/$path'))
          as Map<String, dynamic>;

  @override
  Future<RecipeCatalog> load() async {
    final manifest = await _readJson('manifest.json');
    final categoryData = await _readJson(
      manifest['categories'] as String? ?? 'categories.json',
    );
    final categories = [
      for (final c in categoryData['categories'] as List? ?? const [])
        Category.fromJson(c as Map<String, dynamic>),
    ];

    final recipes = <Recipe>[];
    final seen = <String>{};
    for (final path in manifest['recipes'] as List? ?? const []) {
      // One missing or malformed recipe must not take down the whole catalog.
      try {
        final recipe = Recipe.fromJson(await _readJson(path as String));
        if (seen.add(recipe.id)) recipes.add(recipe);
      } catch (_) {
        continue;
      }
    }
    return RecipeCatalog(categories: categories, recipes: recipes);
  }
}
